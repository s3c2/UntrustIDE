/**
 * @name VSCodeClipboardRead
 * @description reads text from the VS Code clipboard
 * @id js/vscode-clipboard-read
 * @kind problem
 * @tags vscodeAPI
 */

import javascript

from DataFlow::Node source
where
  source =
    API::moduleImport("vscode")
      .getMember("env")
      .getMember("clipboard")
      .getMember("readText")
      .getReturn()
      .asSource()

select source, "clipboard read"