---
layout: default-layout
noTitleIndex: true
needAutoGenerateSidebar: true
title: How can I automatically trigger actions when images arrive on my server side?
keywords: Dynamic Web TWAIN, Document Saving, trigger actions, server side
breadcrumbText: How can I automatically trigger actions when images arrive on my server side?
description: How can I automatically trigger actions when images arrive on my server side?
date: 2021-11-29 18:33:59 +0000
last_modified: 2022-06-10 04:40:03 +0000
---

# Document Saving

## How can I automatically trigger actions when images arrive on my server side?

Dynamic Web TWAIN sends an HTTP POST request to the server when doing an upload. You need to write your server-side script to receive and save the uploaded files. On the server side, any scripting language can be used. In the POST form, the uploaded file has the field name RemoteFile by default, and the server-side script is triggered to process it.

To change the default field name RemoteFile, you can use the API [HttpFieldNameOfUploadedImage](/_articles/info/api/WebTwain_IO.md#httpfieldnameofuploadedimage){:target="_blank"}.

For Server-side Scripting examples, please check [this](/_articles/general-usage/server-side-scripting.md){:target="_blank"}.
