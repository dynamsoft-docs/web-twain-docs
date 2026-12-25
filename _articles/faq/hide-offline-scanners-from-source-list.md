---
layout: default-layout
noTitleIndex: true
needAutoGenerateSidebar: true
title: Can I hide offline scanner devices from the select source list?
keywords: Dynamic Web TWAIN, Capture/ Image Source, hide offline scanners, source list
breadcrumbText: Can I hide offline scanner devices from the select source list?
description: Can I hide offline scanner devices from the select source list?
date: 2021-12-08 03:01:32 +0000
last_modified: 2024-09-19 08:47:35 +0000
---

# Capture/Image Source

## Can I hide offline scanner devices from the select source list?

Generally, the modern scanner drivers have the functionality to auto-hide themselves if they are not connected. If your scanner doesn't hide itself when it is offline, unfortunately, there is no good way to automatically remove this offline device from showing on the source list.

If your requirement is to hide some specific devices (e.g. hide all Epson scanners) from the source list, this could be achieved by using the below example:

```javascript
var sources = DWTObject.GetSourceNames();
for (var i = sources.length - 1; i >= 0; i--) {
  if (sources[i].toLowerCase().indexOf("epson") != -1) {
    sources.splice(i, 1);
  }
}
```

This code only changes the `sources` array. The dialog of `SelectSource()` still shows all sources, so show the names from `sources` in your own list. To select a source with [`SelectSourceByIndex()`](/_articles/info/api/WebTwain_Acquire.md#selectsourcebyindex){:target="_blank"}, use its index in the original `GetSourceNames()` result.
