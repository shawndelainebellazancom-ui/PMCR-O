# PMCR-O Native Copilot

A proprietary VS Code extension that connects to your PMCR-O backend for sovereign AI-assisted code generation.

## Overview

The PMCR-O Native Copilot is the "Eye" in the PMCR-O architecture - a thin client that connects to your .NET Aspire backend (the "Brain") to provide AI-powered code generation with complete sovereignty.

## Features

- **Sovereign AI**: No external API dependencies - connects to your local PMCR-O backend
- **Context-Aware**: Sends file path, language, and workspace context to the backend
- **Progress Tracking**: Visual progress indicators during processing
- **Error Handling**: Comprehensive error messages for connection and backend issues
- **Keybinding**: `Ctrl+Shift+P` (Cmd+Shift+P on Mac) for quick access

## Prerequisites

1. **PMCR-O Backend Running**: The Orchestration API must be running on `http://localhost:5201`
2. **Node.js**: Version 16 or higher
3. **VS Code**: Version 1.74.0 or higher

## Installation

### Development Setup

1. **Clone and setup the project structure**:
   ```bash
   # Project should be structured as:
   # src/ (all .NET projects)
   # clients/ProjectName.Extension/ (this extension)
   ```

2. **Install dependencies**:
   ```bash
   cd clients/ProjectName.Extension
   npm install
   ```

3. **Compile the extension**:
   ```bash
   npm run compile
   ```

4. **Run in development mode**:
   - Open the extension folder in VS Code
   - Press `F5` to launch Extension Development Host
   - Test the extension in the new window

### Production Installation

1. **Package the extension**:
   ```bash
   npm run compile
   npx vsce package
   ```

2. **Install the .vsix file**:
   - In VS Code: `Extensions → Install from VSIX...`
   - Select the generated `.vsix` file

## Usage

### Basic Usage

1. **Select text** in your editor, or place cursor on a line
2. **Press `Ctrl+Shift+P`** (or right-click → "Ask PMCR-O")
3. **The extension sends** your text to the PMCR-O backend
4. **Result is inserted** directly into your editor

### Command Examples

```typescript
// @pmcro generate login form
// @pmcro create user model
// @pmcro add validation to this function
// @pmcro refactor this class
```

### Manual Input

If no text is selected, the extension will prompt you to enter a command manually.

## Configuration

Access settings via `File → Preferences → Settings → Extensions → PMCR-O Copilot`:

- **`pmcro.backendUrl`**: Backend API URL (default: `http://localhost:5201`)
- **`pmcro.timeout`**: Request timeout in milliseconds (default: 30000)

## Architecture

```
┌─────────────────┐    HTTP POST     ┌──────────────────┐
│   VS Code       │ ───────────────► │ Orchestration API │
│   Extension     │                  │   (Port 5201)    │
│   (The Eye)     │ ◄─────────────── │                  │
└─────────────────┘    JSON Response  └──────────────────┘
                                              │
                                              ▼
                                   ┌──────────────────┐
                                   │   PMCR-O Agents  │
                                   │   (The Brain)    │
                                   │                  │
                                   │ - Planner        │
                                   │ - Maker          │
                                   │ - Checker        │
                                   │ - Reflector      │
                                   │ - Recorder       │
                                   └──────────────────┘
```

## Backend Requirements

The extension expects the PMCR-O Orchestration API to:

1. **Accept POST requests** to `/api/workflow/execute`
2. **Receive JSON payload**:
   ```json
   {
     "command": "user's selected text or input",
     "context": {
       "filePath": "current file path",
       "language": "programming language",
       "workspace": "workspace root path"
     }
   }
   ```
3. **Return JSON response**:
   ```json
   {
     "result": "generated code or response"
   }
   ```

## Troubleshooting

### "Cannot connect to PMCR-O backend"
- Ensure the Orchestration API is running on the configured port
- Check `pmcro.backendUrl` setting
- Verify the API is accessible from VS Code

### "Invalid response from PMCR-O backend"
- Check backend logs for errors
- Ensure the API returns the expected JSON format
- Verify the backend can process the command

### Extension not activating
- Check VS Code developer console for errors
- Ensure TypeScript compilation succeeded
- Try reloading VS Code window

## Development

### Building

```bash
npm run compile    # Compile TypeScript
npm run watch      # Watch mode compilation
```

### Testing

```bash
npm run test       # Run test suite
npm run lint       # Run ESLint
```

### Debugging

1. Open extension in VS Code
2. Press `F5` to launch debug session
3. Test in the Extension Development Host window
4. Check Debug Console for logs

## Contributing

This extension is part of the PMCR-O ecosystem. For contributions:

1. Follow the existing code style
2. Add tests for new features
3. Update documentation
4. Ensure TypeScript compilation passes

## License

This extension is part of the PMCR-O project and follows the same licensing terms.
