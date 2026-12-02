import javascript

// A value that VS Code will run as a shell command, that doesn't go through child_process

// terminal.sendText: anyTerminal.sendText(x)
// ShellExecution: new vscode.ShellExecution(cmd, args)
// ProcessExecution: new vscode.ProcessExecution(cmd, args)
// createTerminal shell:  createTerminal({ shellPath, shellArgs })

class VSCodeShellSink extends DataFlow::Node {
  string kind;

  VSCodeShellSink() {
    exists(DataFlow::MethodCallNode call |
      call.getMethodName() = "sendText" and
      not exists(call.getACallee()) and
      this = call.getArgument(0)
    ) and
    kind = "terminal.sendText"
    or
    exists(API::Node vscode | vscode = API::moduleImport("vscode") |
      this = vscode.getMember("ShellExecution").getParameter([0, 1]).asSink() and
      kind = "ShellExecution"
      or
      this = vscode.getMember("ProcessExecution").getParameter([0, 1]).asSink() and
      kind = "ProcessExecution"
      or
      exists(API::Node create | create = vscode.getMember("window").getMember("createTerminal") |
        this = create.getParameter(0).getMember(["shellPath", "shellArgs"]).asSink()
        or
        this = create.getParameter([1, 2]).asSink()
      ) and
      kind = "createTerminal shell"
    )
  }

  string getKind() { result = kind }
}

// text passed to sendText() on any vscode terminal
class TerminalSendTextSink extends VSCodeShellSink {
  TerminalSendTextSink() { this.getKind() = "terminal.sendText" }
}
