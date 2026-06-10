export const meta = {
  name: 'ios-feature',
  description: 'Conductor loop: Fable plans iOS feature, Opus engineers execute in parallel, Fable verifies with bounce-back',
  whenToUse: 'Any iOS feature/refactor spanning >=2 files or touching Auth/Payments/Keychain/Network. Pass the goal as args (string).',
  phases: [
    { title: 'Plan', detail: 'Fable orchestrator decomposes into atomic tasks', model: 'fable' },
    { title: 'Execute', detail: 'Opus engineers implement tasks in parallel', model: 'opus' },
    { title: 'Verify', detail: 'Fable verifier checks vs acceptance criteria + gates', model: 'fable' },
  ],
}

const goal = typeof args === 'string' ? args : (args && args.goal) || 'Implement the requested iOS feature'

const PLAN_SCHEMA = {
  type: 'object',
  required: ['tasks', 'gates'],
  properties: {
    tasks: {
      type: 'array',
      items: {
        type: 'object',
        required: ['id', 'title', 'files', 'layer', 'spec', 'acceptance', 'parallelizable'],
        properties: {
          id: { type: 'number' },
          title: { type: 'string' },
          files: { type: 'array', items: { type: 'string' } },
          layer: { type: 'string' },
          spec: { type: 'string' },
          acceptance: { type: 'array', items: { type: 'string' } },
          dependsOn: { type: 'array', items: { type: 'number' } },
          parallelizable: { type: 'boolean' },
          securityReview: { type: 'boolean' },
        },
      },
    },
    gates: { type: 'array', items: { type: 'string' } },
    blocked: { type: 'string', description: 'set if a required backend endpoint is missing; otherwise empty' },
  },
}

const VERDICT_SCHEMA = {
  type: 'object',
  required: ['accepted', 'gates', 'failing', 'fix'],
  properties: {
    accepted: { type: 'boolean' },
    gates: { type: 'object' },
    failing: { type: 'array', items: { type: 'string' } },
    fix: { type: 'array', items: { type: 'string' } },
  },
}

// ── Beat 1: PLAN (Fable) ──────────────────────────────────────────────
phase('Plan')
const plan = await agent(
  `You are the iOS Orchestrator (Beat 1). Goal:\n\n${goal}\n\n` +
  `Read ARCHITECTURE.md and the relevant existing Swift files. Decompose into atomic, self-contained tasks ` +
  `with exact file targets, specs, and mechanically-checkable acceptance criteria. ` +
  `If the feature needs a backend endpoint that does not exist, set "blocked" and stop. ` +
  `Follow Clean MVVM: one screen = View+ViewModel pair; money = Decimal; tokens in Keychain.`,
  { label: 'plan', phase: 'Plan', agentType: 'ios-orchestrator', schema: PLAN_SCHEMA }
)

if (plan && plan.blocked) {
  log(`BLOCKED — missing backend contract: ${plan.blocked}`)
  return { blocked: plan.blocked, plan }
}
if (!plan || !plan.tasks?.length) {
  log('Planner returned no tasks — surfacing to user.')
  return { error: 'no-plan', plan }
}
log(`Plan: ${plan.tasks.length} task(s), gates: ${(plan.gates || []).join(', ')}`)

// ── Beats 2+3: EXECUTE (Opus) then VERIFY (Fable), with bounce ────────
const gatesLine = (plan.gates || ['G1', 'G2', 'G3']).join(', ')

async function executeAndVerify(task, attempt) {
  const engineerType = /view|component|ui|screen/i.test(task.layer) ? 'swiftui-designer' : 'swift-engineer'
  const exec = await agent(
    `You are an iOS engineer (Beat 2), attempt ${attempt}. Implement EXACTLY this task, in scope only:\n\n` +
    `Title: ${task.title}\nFiles: ${task.files.join(', ')}\nLayer: ${task.layer}\n` +
    `Spec:\n${task.spec}\n\nAcceptance criteria:\n- ${task.acceptance.join('\n- ')}\n\n` +
    `Add/extend the sibling test if you touch a ViewModel or Service. Report any criterion you cannot meet.`,
    { label: `exec:T${task.id}:a${attempt}`, phase: 'Execute', agentType: engineerType }
  )
  const verdict = await agent(
    `You are the iOS Verifier (Beat 3). Verify task ${task.id} ("${task.title}").\n` +
    `Files: ${task.files.join(', ')}\nAcceptance criteria:\n- ${task.acceptance.join('\n- ')}\n\n` +
    `Engineer report:\n${exec}\n\n` +
    `Read the actual files. Run gates appropriate to scope (${gatesLine}). ` +
    `${task.securityReview ? 'This task is security-sensitive (auth/keychain/network) — probe hard. ' : ''}` +
    `Bounce if any criterion or gate fails.`,
    { label: `verify:T${task.id}:a${attempt}`, phase: 'Verify', agentType: 'ios-verifier', schema: VERDICT_SCHEMA }
  )
  return { task, exec, verdict, attempt }
}

async function runTask(task) {
  let result = await executeAndVerify(task, 1)
  let attempt = 1
  while (result.verdict && !result.verdict.accepted && attempt < 3) {
    attempt++
    log(`Task ${task.id} bounced (attempt ${attempt - 1}): ${(result.verdict.failing || []).join('; ')}`)
    // hand the failing diff back to a fresh engineer with the fix list appended to the spec
    const fixSpec = { ...task, spec: `${task.spec}\n\nVERIFIER BOUNCE — fix these:\n- ${(result.verdict.fix || []).join('\n- ')}` }
    result = await executeAndVerify(fixSpec, attempt)
  }
  return result
}

// dependency-aware: parallel wave for parallelizable+no-deps, then the rest sequentially
const parallelTasks = plan.tasks.filter(t => t.parallelizable && !(t.dependsOn?.length))
const serialTasks = plan.tasks.filter(t => !(t.parallelizable && !(t.dependsOn?.length)))

const results = []
if (parallelTasks.length) {
  log(`Parallel wave: tasks ${parallelTasks.map(t => t.id).join(', ')}`)
  results.push(...(await parallel(parallelTasks.map(t => () => runTask(t)))))
}
for (const t of serialTasks) {
  results.push(await runTask(t))
}

const clean = results.filter(Boolean)
const accepted = clean.filter(r => r.verdict?.accepted)
const unresolved = clean.filter(r => !r.verdict?.accepted)

log(`Done: ${accepted.length}/${clean.length} tasks accepted` + (unresolved.length ? `, ${unresolved.length} need user attention` : ''))

return {
  goal,
  taskCount: plan.tasks.length,
  accepted: accepted.map(r => r.task.title),
  unresolved: unresolved.map(r => ({ task: r.task.title, failing: r.verdict?.failing, fix: r.verdict?.fix })),
  gates: plan.gates,
}
