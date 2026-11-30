import javascript
import DataFlow::PathGraph

import Clipboard

class ClipboardToNetwork extends TaintTracking::Configuration {
  ClipboardToNetwork() {
    this = "ClipboardToNetwork"
  }

  override predicate isSource(DataFlow::Node source) {
    source instanceof ClipboardReadSource
  }

  override predicate isSink(DataFlow::Node sink) {
    exists(ClientRequest r |
      sink = r.getHost()
      or
      sink = r.getUrl()
    )
  }
}

from ClipboardToNetwork cfg,
     DataFlow::PathNode source,
     DataFlow::PathNode sink
where
     cfg.hasFlowPath(source, sink)

select
  sink.getNode(),
  source,
  sink,
  "Network request depends on clipboard contents."