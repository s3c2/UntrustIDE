import javascript

class ClipboardReadSource extends DataFlow::Node {
  ClipboardReadSource() {
    this =
      API::moduleImport("vscode")
        .getMember("env")
        .getMember("clipboard")
        .getMember("readText")
        .getReturn()
        .asSource()
  }
}