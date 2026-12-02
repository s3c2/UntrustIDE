/**
 * @name vs code terminal and task commands
 * @description lists every value VS Code runs as a shell command
 *              (terminal sendText, ShellExecution, ProcessExecution, createTerminal shell)
 * @kind problem
 * @problem.severity recommendation
 * @id js/untrustide/terminal-sendtext
 */

import javascript
import VSCodeTerminal

from VSCodeShellSink sink
select sink, "value run as a shell command by VS Code (" + sink.getKind() + ")"
