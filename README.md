# PMCR-O Architecture Template

A redistributable .NET template for building full-stack agent architectures with gRPC services, AppHost orchestration, and cross-platform support.

## Prerequisites

- **.NET 10.0** or later
- **Python 3.8+** (for Recorder component)
- **Docker** (for containerized services)

## Installation

Install the template locally:

```bash
dotnet new install .
```

## Usage

### Create a new project from template

```bash
dotnet new pmcro -n YourProjectName
```

### Run the application

Navigate to your project directory and run:

```bash
dotnet run --project YourProjectName.AppHost
```

## Architecture Components

This template includes:

- **AppHost**: Orchestration and service discovery
- **ServiceDefaults**: Shared service configuration and extensions
- **CheckerService**: gRPC service for validation logic
- **MakerService**: gRPC service for creation/processing logic
- **PlannerService**: gRPC service for planning/coordination logic
- **ReflectorService**: gRPC service for reflection/analysis logic
- **Recorder**: Python component for data recording and processing

## Template Assets

The `templates/` directory contains workflow configurations:
- `pmcro-workflow.yaml`: Main workflow orchestration
- `pmcro-kotlin-android.yaml`: Android/Kotlin integration workflows