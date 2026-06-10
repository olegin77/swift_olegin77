//
//  SwipeBackModifier.swift
//  tezco_ios
//
//  Enables swipe-from-left-edge to go back in NavigationStack (even when nav bar is hidden).
//

import SwiftUI
import UIKit

/// Hosts a minimal UIKit view to find the UINavigationController and enable interactivePopGestureRecognizer.
private struct SwipeBackEnabler: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        let v = UIView()
        v.backgroundColor = .clear
        return v
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        DispatchQueue.main.async {
            guard let vc = uiView.next(of: UIViewController.self) else { return }
            guard let nav = vc.navigationController, nav.viewControllers.count > 1 else { return }
            nav.interactivePopGestureRecognizer?.isEnabled = true
            nav.interactivePopGestureRecognizer?.delegate = nil
        }
    }
}

private extension UIResponder {
    func next<T: UIResponder>(of type: T.Type) -> T? {
        var r: UIResponder? = self
        while let n = r?.next {
            if let t = n as? T { return t }
            r = n
        }
        return nil
    }
}

extension View {
    /// Ensures swipe-from-left-edge navigates back when this view is inside a NavigationStack and not the root.
    func enableSwipeBack() -> some View {
        background(SwipeBackEnabler())
    }

    /// When `enable` is true, enables swipe back; when false, does nothing (avoids gesture conflicts on root PIN screen).
    @ViewBuilder
    func enableSwipeBack(enable: Bool) -> some View {
        if enable {
            background(SwipeBackEnabler())
        } else {
            self
        }
    }

    /// When `trigger` becomes true, pops the current navigation stack to root and resets the trigger.
    func popToRootWhenTriggered(_ trigger: Binding<Bool>) -> some View {
        background(PopToRootEnabler(trigger: trigger))
    }
}

/// When trigger is true, finds the UINavigationController and pops to root, then sets trigger to false.
private struct PopToRootEnabler: UIViewRepresentable {
    @Binding var trigger: Bool

    func makeUIView(context: Context) -> UIView {
        let v = UIView()
        v.backgroundColor = .clear
        return v
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        guard trigger else { return }
        DispatchQueue.main.async {
            guard let vc = uiView.next(of: UIViewController.self),
                  let nav = vc.navigationController,
                  nav.viewControllers.count > 1 else {
                trigger = false
                return
            }
            nav.popToRootViewController(animated: true)
            trigger = false
        }
    }
}
