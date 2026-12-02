/*
 * stripped versions of the file-read and network-response sources
 *
 * FileSystemReadAccess and ClientRequest on their own count every read and
 * every response as untrusted, these classes drop those cases
 *
 */

import javascript

/*
 * if e names a location that belongs to the extension itself not to the workspace
 */
private predicate isExtensionOwnPath(Expr e) {
  e.(VarAccess).getName() = ["__dirname", "__filename"]
  or
  e.(PropAccess).getPropertyName() =
    [
      "extensionPath", "extensionUri", "globalStoragePath", "globalStorageUri", "storagePath",
      "storageUri", "logPath", "logUri"
    ]
  or
  e.(MethodCallExpr).getMethodName() = "asAbsolutePath"
}

/*
 * file read where path isnt built from the extension's own folder
 */
class UntrustedFileRead extends DataFlow::Node instanceof FileSystemReadAccess {
  UntrustedFileRead() {
    not exists(DataFlow::Node n |
      DataFlow::localFlowStep*(n, super.getAPathArgument()) and
      isExtensionOwnPath(n.asExpr().getAChildExpr*())
    )
  }

  // gets a node holding the data read
  DataFlow::Node getADataNode() { result = super.getADataNode() }

  // gets arg that gives the path of file read 
  DataFlow::Node getAPathArgument() { result = super.getAPathArgument() }
}

/*
 * if url always points at one fixed https host
 */
private predicate isHardcodedHttpsUrl(DataFlow::Node url) {
  exists(DataFlow::Node n | DataFlow::localFlowStep*(n, url) |
    n.getStringValue().regexpMatch("(?i)https://[^/?#]+.*")
    or
    n.(StringOps::ConcatenationRoot).getFirstLeaf().getStringValue()
        .regexpMatch("(?i)https://[^/?#]+[/?#].*")
  )
}

/*
 * http request where url isnt hardcoded https endpoint
 */
class UntrustedClientRequest extends DataFlow::Node instanceof ClientRequest {
  UntrustedClientRequest() { not isHardcodedHttpsUrl(super.getUrl()) }

  // gets node holding data from response
  DataFlow::Node getAResponseDataNode() { result = super.getAResponseDataNode() }
}
