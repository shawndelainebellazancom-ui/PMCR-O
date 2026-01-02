import * as vscode from 'vscode';
import axios from 'axios';

export function activate(context: vscode.ExtensionContext) {
    console.log('PMCR-O Native Copilot is now active!');

    // Register the command
    const disposable = vscode.commands.registerCommand('pmcro.execute', async () => {
        await executePMCRCommand();
    });

    context.subscriptions.push(disposable);
}

export function deactivate() {
    console.log('PMCR-O Native Copilot deactivated');
}

async function executePMCRCommand() {
    const editor = vscode.window.activeTextEditor;
    if (!editor) {
        vscode.window.showErrorMessage('No active editor found');
        return;
    }

    // Get selected text or current line
    let selectedText: string = editor.selection.isEmpty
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
            const response = await axios.post(`${backendUrl}/api/workflow/execute`, {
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
            } else {
                throw new Error('Invalid response from PMCR-O backend');
            }

        } catch (error: any) {
            console.error('PMCR-O Error:', error);

            let errorMessage = 'Failed to execute PMCR-O command';

            if (error.code === 'ECONNREFUSED') {
                errorMessage = 'Cannot connect to PMCR-O backend. Make sure the Orchestration API is running.';
            } else if (error.response) {
                errorMessage = `PMCR-O backend error: ${error.response.status} - ${error.response.data?.message || 'Unknown error'}`;
            } else if (error.message) {
                errorMessage = `PMCR-O error: ${error.message}`;
            }

            vscode.window.showErrorMessage(errorMessage);
        }
    });
}
