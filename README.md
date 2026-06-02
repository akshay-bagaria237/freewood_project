# Freewood – Wood Nuts Puzzle

## Overview

Freewood is an Android puzzle game built using the Godot Engine. The project was developed end-to-end, including gameplay systems, procedural level generation, analytics integration, monetization systems, deployment, optimization, and post-launch analysis.

The project was deployed on Google Play and reached over 5000 installs through user acquisition campaigns, providing real-world data on player behavior, retention, engagement, and monetization.

---

## Key Features

* Procedural infinite-level generation
* Multiple gameplay stages and mechanics
* Modular scene and object architecture
* Event-driven communication using signals
* Firebase Analytics integration
* AdMob monetization
* In-app purchases and in-app reviews
* Custom shaders, animations, and sound systems
* Android deployment and optimization

---

## Technical Highlights

### Procedural Level Generation

A procedural generation system was developed to automatically create playable puzzle levels without manual design. The generator applies gameplay constraints and progression rules to produce varied content while maintaining solvability and difficulty progression.

### Modular Game Architecture

Gameplay was implemented using reusable scene components and loosely coupled systems. Communication between gameplay, UI, progression, and animation systems was managed through Godot signals and shared state abstractions.

### Analytics and Telemetry

Firebase Analytics was integrated to track player behavior, retention, progression, and engagement metrics. This enabled analysis of user funnels, level completion behavior, and post-launch performance.

### Monetization Systems

The game includes:

* Rewarded advertisements
* Interstitial advertisements
* In-app purchases
* In-app review prompts

These systems were integrated into the gameplay loop while maintaining player experience.

### Performance Optimization

The project was optimized for stable execution on mid-range Android devices through runtime profiling, scene optimization, and efficient object management.

---

## Results

* 5000+ installs
* D1 retention ≈ 20%
* D7 retention ≈ 6%
* D30 retention ≈ 2.5%
* Average engagement per user ≈ 50 minutes lifetime
* Average sessions per user ≈ 5–6
* Average levels played per user ≈ 60

---

## Technologies Used

* Godot Engine
* GDScript
* Firebase Analytics
* Google AdMob
* Google Play Services

---

## Lessons Learned

This project provided experience with:

* Production software deployment
* Analytics-driven iteration
* Procedural content generation
* Event-driven architecture
* Mobile performance optimization
* Monetization systems
* User acquisition and retention analysis

The project was particularly valuable in understanding how engineering decisions interact with real-world user behavior after deployment.
