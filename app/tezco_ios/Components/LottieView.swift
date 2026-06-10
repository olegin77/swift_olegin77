//
//  LottieView.swift
//  tezco_ios
//
//  SwiftUI wrapper for Lottie animation (lottie-spm package).
//  Resumes animation when app returns from background.
//  Pauses when isActive is false (e.g. hidden tab) to reduce GPU load.
//

import SwiftUI
import Lottie

struct LottieView: UIViewRepresentable {
    /// Animation name: filename without extension (e.g. "Waves" for Waves.json).
    var animationName: String
    /// Playback speed: 1.0 = normal, < 1 = slower (e.g. 0.5 = half speed).
    var speed: CGFloat = 0.5
    var loopMode: LottieLoopMode = .loop
    var contentMode: UIView.ContentMode = .scaleAspectFill
    /// When this value changes, animation is resumed (e.g. when returning from a pushed screen).
    var resumeTrigger: Int = 0
    /// When false, animation is paused (e.g. tab is not selected).
    var isActive: Bool = true

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> UIView {
        let container = UIView()
        container.backgroundColor = .clear

        let animationView = LottieAnimationView()
        animationView.loopMode = loopMode
        animationView.contentMode = contentMode
        animationView.backgroundBehavior = .pause
        animationView.animationSpeed = speed
        animationView.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(animationView)

        NSLayoutConstraint.activate([
            animationView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            animationView.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            animationView.topAnchor.constraint(equalTo: container.topAnchor),
            animationView.bottomAnchor.constraint(equalTo: container.bottomAnchor),
        ])

        context.coordinator.animationView = animationView
        context.coordinator.lastAnimationName = animationName
        context.coordinator.lastSpeed = speed
        context.coordinator.isActive = isActive

        let targetName = animationName
        let shouldPlay = isActive
        DispatchQueue.global(qos: .userInitiated).async {
            let animation = LottieAnimation.named(targetName, bundle: .main, subdirectory: "lotties")
                ?? LottieAnimation.named(targetName, bundle: .main)
            DispatchQueue.main.async {
                guard context.coordinator.lastAnimationName == targetName else { return }
                animationView.animation = animation
                if shouldPlay { animationView.play() }
            }
        }

        context.coordinator.observeForeground()

        return container
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        let av = context.coordinator.animationView

        if context.coordinator.lastAnimationName != animationName {
            context.coordinator.lastAnimationName = animationName
            let targetName = animationName
            let targetSpeed = speed
            let shouldPlay = isActive
            DispatchQueue.global(qos: .userInitiated).async {
                let animation = LottieAnimation.named(targetName, bundle: .main, subdirectory: "lotties")
                    ?? LottieAnimation.named(targetName, bundle: .main)
                DispatchQueue.main.async {
                    guard context.coordinator.lastAnimationName == targetName else { return }
                    av?.animation = animation
                    av?.animationSpeed = targetSpeed
                    if shouldPlay { av?.play() }
                }
            }
        } else if context.coordinator.lastSpeed != speed {
            context.coordinator.lastSpeed = speed
            av?.animationSpeed = speed
        }

        if context.coordinator.isActive != isActive {
            context.coordinator.isActive = isActive
            if isActive {
                av?.play()
            } else {
                av?.pause()
            }
        }

        if context.coordinator.lastResumeTrigger != resumeTrigger {
            context.coordinator.lastResumeTrigger = resumeTrigger
            if isActive { av?.play() }
        }
    }

    static func dismantleUIView(_ uiView: UIView, coordinator: Coordinator) {
        coordinator.stopObserving()
    }

    final class Coordinator {
        var animationView: LottieAnimationView?
        var lastResumeTrigger: Int = 0
        var lastAnimationName: String = ""
        var lastSpeed: CGFloat = 0
        var isActive: Bool = true
        private var foregroundObserver: NSObjectProtocol?

        func observeForeground() {
            guard foregroundObserver == nil else { return }
            foregroundObserver = NotificationCenter.default.addObserver(
                forName: UIApplication.willEnterForegroundNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                guard self?.isActive == true else { return }
                self?.animationView?.play()
            }
        }

        func stopObserving() {
            if let observer = foregroundObserver {
                NotificationCenter.default.removeObserver(observer)
                foregroundObserver = nil
            }
        }
    }
}
