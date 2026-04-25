//
//  OnboardingViewModel.swift
//  TaskTracker
//
//  Created by Ground 4 on 25/02/26.
//
import Foundation
final class OnboardingViewModel{
    private(set) var currentPage = 0
    
    private let pages: [OnboardingPage] = [
        OnboardingPage(
            title: "Track tasks effortlessly",
            subtitle: "Track maz lst of effortlessely, and track tnshs opportunitily"
        ),
        OnboardingPage( title: "Set reminders", subtitle: "set reminders, reminders your ema"
            ),
        OnboardingPage( title: "Achieve goals", subtitle: "Achieve goals for achioing and select your goals"
        )
        ]
    var numberOfPages: Int {
        return pages.count
    }
    var isLastPage: Bool {
        return currentPage == pages.count - 1
    }
    
    var currentPageData: OnboardingPage {
        return pages[currentPage]
    }
    
    func goToNextPage() {
        if currentPage < pages.count - 1 {
            currentPage += 1
        }
    }
    var imageName: String {
        return "Imageforonboardin"
    }
    
    // this is important boolean
    
    func finishOnboarding() {
        UserDefaults.standard.set(true, forKey: "hasSeenOnboarding")
    }
    
}

