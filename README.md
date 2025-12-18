# Bank Queue Management System

A Flutter web application that simulates a bank with multiple tellers and compares two queue disciplines: a single centralized queue versus multiple queues (one per teller). The system runs a configurable "bank day" and updates results every few seconds in real time.

## Project Overview

The application models a bank where customers arrive randomly and are served by several tellers. It compares two strategies:

1. **Single Centralized Queue**: one line feeds all tellers; the next free teller serves the next person in that single line.
2. **Multiple Queues**: each teller has their own line; customers join the shortest line when they arrive.

The UI is optimized for web/desktop: a centered dashboard layout with a header, parameter controls, side‑by‑side visualizations, statistics panels, and comparison charts.

## Features

- Stochastic customer arrivals (Poisson process, rate per minute configurable).
- Exponential service times with configurable average service duration.
- Real‑time simulation of a full bank day:
  - You control **bank day length (minutes)** and **step size (minutes per tick)**.
  - Every few seconds of real time, the simulator advances by one step and updates the UI.
- Comparison of two systems in parallel:
  - Single centralized queue.
  - Multiple per‑teller queues.
- Key performance metrics:
  - Total customers arrived/served/rejected during the current bank day.
  - Average waiting time.
  - Average time in system.
  - Teller utilization percentage.
  - Maximum and minimum queue lengths.
- Responsive web UI (side‑by‑side on wide screens, stacked on narrow screens).

## Getting Started

### Prerequisites

- Flutter SDK (3.9.2 or higher)
- Dart SDK

### Installation

1. Clone the repository:
   ```
   git clone <repository-url>
   ```

2. Navigate to the project directory:
   ```
   cd bank_queue_system
   ```

3. Install dependencies:
   ```
   flutter pub get
   ```

### Running the Application

To run the application in a web browser:

```
flutter run -d chrome
```

Or to build for web deployment:

```
flutter build web
```

## Project Structure

```text
lib/
├── main.dart                 Entry point and main dashboard UI
└── src/
    ├── models/               Core data models (Customer, Teller, QueueModel, SimulationStatistics)
    ├── simulation/           SimulationEngine (discrete‑event style loop)
    └── widgets/              UI components (queue visualization, statistics cards, charts)
```

## Simulation Model

### Parameters and configuration

The main screen exposes these parameters (with sensible defaults so you can just press "Run Simulation"):

- **Min tellers / Max tellers**: lower and upper bound for the number of tellers.
- **Max clients per queue**: capacity per queue; arrivals beyond this are rejected.
- **Avg arrivals per minute**: expected arrival rate (Poisson). Default ≈ 1.2 customers/minute.
- **Avg service time (min)**: average service duration per customer (Exponential). Default = 1 minute.
- **Bank day length (min)**: total simulated duration of a bank day (default 480 minutes = 8 hours).
- **Step size (min per tick)**: how many simulated minutes are advanced on each periodic update.

### How a run works

1. When you press **Run Simulation**, the app resets all aggregated statistics and progress.
2. Each step uses `SimulationEngine` to simulate a window of time equal to the step size for both queue systems and accumulates statistics into “served today” totals.
3. The run continues until the simulated time reaches the bank day length or you press **Stop** or **Reset**.

### Controls

- **Run Simulation**: starts a new bank day (clears previous results).
- **Stop**: stops the periodic steps but keeps the current day’s results visible.
- **Reset**: stops and clears all results and progress.
- **Restart**: equivalent to Reset + Run with the current parameter values.

## Course Requirements

This project supports a Modeling and Simulation course by providing:

1. **Problem Statement and Assumptions**
   - Bank with multiple tellers and stochastic arrivals/services.
   - Comparison of single centralized queue vs multiple per‑teller queues.
2. **Simulation Model**
   - Discrete‑event style simulation engine with Poisson arrivals and exponential services.
   - Configurable parameters and realistic daily volume (~500–700 customers per day using defaults).
3. **Comparative Analysis**
   - Direct visual and numerical comparison of key performance metrics for both queue disciplines.
4. **Documentation**
   - This README plus the in‑app descriptions provide a structured explanation suitable as a final report.

## Technologies Used

- Flutter (Web target)
- Dart
- `fl_chart` for data visualization

