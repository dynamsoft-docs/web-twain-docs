---
layout: default-layout
noTitleIndex: true
needAutoGenerateSidebar: true
title: How can I show the default image editor tool?
keywords: Dynamic Web TWAIN, Image Editing, show default image editor
breadcrumbText: How can I show the default image editor tool?
description: How can I show the default image editor tool?
date: 2021-12-09 09:25:33 +0000
last_modified: 2026-12-22 00:00:00 +0000
---

# Image Editing

## How can I show the default image editor tool?

The image editor can be easily integrated by using the code sample provided below.

```javascript
// The below command will use the default settings in which it shows all buttons in toolbar and also takes up entire screen.
var imageEditor = DWTObject.Viewer.createImageEditor();
imageEditor.show();
```

To show the image editor beside the thumbnail viewer instead, see [Showing the Image Editor](/_articles/general-usage/image-editor.md).

If you are looking to customize the settings of the image editor before integrating it, you can change the properties mentioned on [this link](/_articles/info/api/WebTwain_Viewer.md#createimageeditor){:target="_blank"}.
