---
layout: default-layout
noTitleIndex: true
needAutoGenerateSidebar: true
title: Error -1021 - The feeder detected multiple pages
keywords: Dynamic Web TWAIN, Error Troubleshooting, -1021, multiple pages, double feed
breadcrumbText: Error -1021 - The feeder detected multiple pages
description: Error -1021 - The feeder detected multiple pages
date: 2026-12-28 00:00:00 +0000
last_modified: 2026-12-28 00:00:00 +0000
---

# Error Troubleshooting

## Error -1021 - The feeder detected multiple pages

### Symptom

A scan stops with error `-1021`, "The feeder detected multiple pages".

### Cause

The scanner detected a double feed: the feeder pulled in two or more sheets at once, for example because they overlap or are stuck together, so pages can be missed.

### Resolution

Catch the error in your scan call, using the `catch` of [AcquireImageAsync()](/_articles/info/api/WebTwain_Acquire.md#acquireimageasync){:target="_blank"} or the failure callback of [AcquireImage()](/_articles/info/api/WebTwain_Acquire.md#acquireimage){:target="_blank"}.

Pages scanned before the error are typically still in the buffer, but this depends on the scanner manufacturer. Check [HowManyImagesInBuffer](/_articles/info/api/WebTwain_Buffer.md#howmanyimagesinbuffer){:target="_blank"} to see what you have received.

Some scanners support changing their double-feed detection logic or configuration through the following TWAIN capabilities, which you can set with [setCapabilities()](/_articles/info/api/WebTwain_Acquire.md#setcapabilities){:target="_blank"}:

| Capability | Code | Description |
|:-|:-|:-|
| `CAP_DOUBLEFEEDDETECTION` | `0x103F` | Enables or disables double feed detection (ultrasonic, by length or infrared). |
| `CAP_DOUBLEFEEDDETECTIONLENGTH` | `0x1040` | Sets the minimum length for detecting a double feed, when detecting by length. |
| `CAP_DOUBLEFEEDDETECTIONSENSITIVITY` | `0x1041` | Sets how sensitive the ultrasonic double feed detection is. |
| `CAP_DOUBLEFEEDDETECTIONRESPONSE` | `0x1042` | Sets how the scanner responds when it detects a double feed. |

Supported capabilities and their values vary by scanner. Use the [online capabilities demo](https://demo.dynamsoft.com/web-twain/capabilities){:target="_blank"} to check what yours supports, then see [how to use a capability](/_articles/faq/custom-capability.md){:target="_blank"}.
