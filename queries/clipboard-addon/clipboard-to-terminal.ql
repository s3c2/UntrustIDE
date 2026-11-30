/**
 * @name clipboard to VS Code terminal
 * @description clipboard contents reaching terminal.sendText()
 * @kind path-problem
 * @problem.severity error
 * @id js/untrustide/clipboard-to-terminal
 */

import javascript
import DataFlow::PathGraph

import Clipboard

class ClipboardToTerminal extends TaintTracking::Configuration {
  ClipboardToTerminal() {
    this = "ClipboardToTerminal"
  }

  override predicate isSource(DataFlow::Node source) {
    source instanceof ClipboardReadSource
  }

  override predicate isSink(DataFlow::Node sink) {
    exists(API::Node window, API::Node terminal |
      window = API::moduleImport("vscode").getMember("window") and
      (
        terminal = window.getMember("createTerminal").getReturn() or
        terminal = window.getMember("activeTerminal") or
        terminal = window.getMember("terminals").getAMember()
      ) and
      sink = terminal.getMember("sendText").getParameter(0).asSink()
    )
  }
}

from ClipboardToTerminal cfg,
     DataFlow::PathNode source,
     DataFlow::PathNode sink

where
  cfg.hasFlowPath(source, sink)

select
  sink.getNode(),
  source,
  sink,
  "Terminal command depends on clipboard contents."