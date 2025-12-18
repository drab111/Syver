//
//  Route.swift
//  Syver
//
//  Created by Wiktor Drab on 20/11/2025.
//

enum Route: Hashable {
    // General
    case home, info, settings, overview, setup
    
    // Features
    case autoscroll, blocker, clicker
    
    // OpenRouter
    case orabout, orapi, ormodel
    
    // Summaries
    case summaries, details(Summary)
}
