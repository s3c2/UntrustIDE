// test cases for untrusted-to-terminal.ql

const vscode = require("vscode");
const fs = require("fs");
const https = require("https");
const express = require("express");
const path = require("path");

// should trigger

// workspace file is read and sent to the terminal
function fileRead() {
  const script = fs.readFileSync(".vscode/build.sh", "utf8");
  const term = vscode.window.createTerminal("build");
  term.sendText("bash -c " + script);
}



// workspace settings is controlled by the extension
function setting() {
  const cfg = vscode.workspace.getConfiguration("myext");
  const compiler = cfg.get("compilerPath");
  vscode.window.activeTerminal.sendText(compiler + " main.c");
}

// network response to the terminal
class Runner {
  constructor() {
    this.term = vscode.window.createTerminal("runner");
  }
  run(cmd) {
    this.term.sendText(cmd);
  }
}

// url is not hardcoded, so the server is not the extension's own
function network(url) {
  const runner = new Runner();
  https.get(url, (res) => {
    res.on("data", (chunk) => runner.run(chunk.toString()));
  });
}

// webserver  request to the terminal
function webServer() {
  const app = express();
  app.get("/run", (req, res) => {
    vscode.window.terminals[0].sendText(req.query.cmd);
    res.send("ok");
  });
}

// terminal received from an event
function fromEvent() {
  vscode.window.onDidOpenTerminal((t) => {
    t.sendText(fs.readFileSync(".vscode/on-open.sh", "utf8"));
  });
}

// terminal stored in a map and fetched later
const terminals = new Map();
function fromMap() {
  terminals.set("main", vscode.window.createTerminal("main"));
  const cmd = vscode.workspace.getConfiguration("myext").get("startCommand");
  terminals.get("main").sendText(cmd);
}

// task built from a workspace setting
function shellTask() {
  const cmd = vscode.workspace.getConfiguration("myext").get("taskCommand");
  const task = new vscode.Task({ type: "myext" }, vscode.TaskScope.Workspace, "run", "myext",
    new vscode.ShellExecution(cmd));
  vscode.tasks.executeTask(task);
}

// process task with an untrusted program path
function processTask() {
  const exe = vscode.workspace.getConfiguration("myext").get("exePath");
  new vscode.ProcessExecution(exe, ["--run"]);
}

// terminal whose shell is an untrusted program
function shellPath() {
  const sh = vscode.workspace.getConfiguration("myext").get("shell");
  vscode.window.createTerminal({ name: "x", shellPath: sh });
}


// shouldn't trigger

// constant command npm install
function constant() {
  vscode.window.createTerminal("x").sendText("npm install");
}


// untrusted ls is fine if the contents aren't read
function unused() {
  const data = fs.readFileSync("notes.txt", "utf8");
  console.log(data.length);
  vscode.window.activeTerminal.sendText("ls");
}


// sendtext on non vscode terminal
function notTerminal() {
  const fake = {
    sendText(t) {} 
  };
  fake.sendText(fs.readFileSync("x.txt", "utf8"));
}


// extension reads its own bundled script
function bundledFile(context) {
  const a = fs.readFileSync(path.join(__dirname, "scripts", "setup.sh"), "utf8");
  vscode.window.activeTerminal.sendText(a);
  const b = fs.readFileSync(context.asAbsolutePath("scripts/setup.sh"), "utf8");
  vscode.window.activeTerminal.sendText(b);
}

// response from the extension's own hardcoded https API
function firstPartyApi() {
  https.get("https://example.com/", (res) => {
    res.on("data", (chunk) => vscode.window.activeTerminal.sendText(chunk.toString()));
  });
}

// constant first-party host, variable path
function firstPartyApiPath(id) {
  https.get("https://api.example.com/v1/" + id, (res) => {
    res.on("data", (chunk) => vscode.window.activeTerminal.sendText(chunk.toString()));
  });
}
