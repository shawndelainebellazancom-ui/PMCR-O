"use strict";
var __createBinding = (this && this.__createBinding) || (Object.create ? (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    var desc = Object.getOwnPropertyDescriptor(m, k);
    if (!desc || ("get" in desc ? !m.__esModule : desc.writable || desc.configurable)) {
      desc = { enumerable: true, get: function() { return m[k]; } };
    }
    Object.defineProperty(o, k2, desc);
}) : (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    o[k2] = m[k];
}));
var __setModuleDefault = (this && this.__setModuleDefault) || (Object.create ? (function(o, v) {
    Object.defineProperty(o, "default", { enumerable: true, value: v });
}) : function(o, v) {
    o["default"] = v;
});
var __importStar = (this && this.__importStar) || (function () {
    var ownKeys = function(o) {
        ownKeys = Object.getOwnPropertyNames || function (o) {
            var ar = [];
            for (var k in o) if (Object.prototype.hasOwnProperty.call(o, k)) ar[ar.length] = k;
            return ar;
        };
        return ownKeys(o);
    };
    return function (mod) {
        if (mod && mod.__esModule) return mod;
        var result = {};
        if (mod != null) for (var k = ownKeys(mod), i = 0; i < k.length; i++) if (k[i] !== "default") __createBinding(result, mod, k[i]);
        __setModuleDefault(result, mod);
        return result;
    };
})();
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.activate = activate;
exports.deactivate = deactivate;
const vscode = __importStar(require("vscode"));
const axios_1 = __importDefault(require("axios"));
function activate(context) {
    console.log('PMCR-O Native Copilot is now active!');
    // Register the command
    const disposable = vscode.commands.registerCommand('pmcro.execute', async () => {
        await executePMCRCommand();
    });
    context.subscriptions.push(disposable);
}
function deactivate() {
    console.log('PMCR-O Native Copilot deactivated');
}
async function executePMCRCommand() {
    const editor = vscode.window.activeTextEditor;
    if (!editor) {
        vscode.window.showErrorMessage('No active editor found');
        return;
    }
    // Get selected text or current line
    let selectedText = editor.selection.isEmpty
        ? editor.document.lineAt(editor.selection.active.line).text.trim()
        : editor.document.getText(editor.selection).trim();
    if (!selectedText) {
        // If no text selected, show input box
        const inputText = await vscode.window.showInputBox({
            prompt: 'Enter your PMCR-O command',
            placeHolder: '// @pmcro generate login form'
        });
        if (!inputText) {
            return;
        }
        selectedText = inputText;
    }
    // Show progress indicator
    await vscode.window.withProgress({
        location: vscode.ProgressLocation.Notification,
        title: 'PMCR-O Processing...',
        cancellable: true
    }, async (progress, _token) => {
        try {
            const backendUrl = vscode.workspace.getConfiguration('pmcro').get('backendUrl', 'http://localhost:5201');
            const timeout = vscode.workspace.getConfiguration('pmcro').get('timeout', 30000);
            progress.report({ increment: 10, message: 'Sending request to PMCR-O backend...' });
            // Send request to PMCR-O Orchestration API
            const response = await axios_1.default.post(`${backendUrl}/api/workflow/execute`, {
                command: selectedText,
                context: {
                    filePath: editor.document.fileName,
                    language: editor.document.languageId,
                    workspace: vscode.workspace.workspaceFolders?.[0]?.uri.fsPath
                }
            }, {
                timeout: timeout,
                headers: {
                    'Content-Type': 'application/json'
                }
            });
            progress.report({ increment: 80, message: 'Processing response...' });
            if (response.data && response.data.result) {
                // Insert result into editor
                const insertPosition = editor.selection.isEmpty
                    ? editor.selection.active
                    : editor.selection.end;
                await editor.edit(editBuilder => {
                    editBuilder.insert(insertPosition, `\n${response.data.result}\n`);
                });
                progress.report({ increment: 10, message: 'Complete!' });
                vscode.window.showInformationMessage('PMCR-O command executed successfully!');
            }
            else {
                throw new Error('Invalid response from PMCR-O backend');
            }
        }
        catch (error) {
            console.error('PMCR-O Error:', error);
            let errorMessage = 'Failed to execute PMCR-O command';
            if (error.code === 'ECONNREFUSED') {
                errorMessage = 'Cannot connect to PMCR-O backend. Make sure the Orchestration API is running.';
            }
            else if (error.response) {
                errorMessage = `PMCR-O backend error: ${error.response.status} - ${error.response.data?.message || 'Unknown error'}`;
            }
            else if (error.message) {
                errorMessage = `PMCR-O error: ${error.message}`;
            }
            vscode.window.showErrorMessage(errorMessage);
        }
    });
}
//# sourceMappingURL=extension.js.map