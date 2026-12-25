---
layout: default-layout
noTitleIndex: true
needAutoGenerateSidebar: true
title: How can I get a list of supported resolution/DPI values from the document scanner?
keywords: Dynamic Web TWAIN, Capture/ Image Source, supported resolution, DPI
breadcrumbText: How can I get a list of supported resolution/DPI values from the document scanner?
description: How can I get a list of supported resolution/DPI values from the document scanner?
date: 2021-12-08 03:01:32 +0000
last_modified: 2026-07-29 08:01:45 +0000
---

# Capture/Image Source

## How can I get a list of supported resolution/DPI values from the document scanner?

You can use capability negotiation to get all the resolutions supported by the scanner.

Steps:

- Step-1: Use [getCapabilities](/_articles/info/api/WebTwain_Acquire.md#getcapabilities){:target="_blank"} to get all capabilities of the current data source,

```javascript
DWTObject.OpenSource();
DWTObject.getCapabilities(
  function () {
    console.log(arguments);
  },
  function (error) {
    console.log(error);
  }
);
```

and then find the capability corresponding to the resolution. Normally, it is called ICAP_XRESOLUTION.

![Console output with the details of the capability ICAP_XRESOLUTION](/assets/imgs/capability-resolution.png)

- Step-2: Call the following code to get all the resolutions supported by the scanner.

```javascript
DWTObject.OpenSource();
DWTObject.getCapabilities(
  function (result) {
    for (var i = 0; i < result.length; i++) {
      if (result[i].capability.value === Dynamsoft.DWT.EnumDWT_Cap.ICAP_XRESOLUTION) {
        if (result[i].conType.label === 'TWON_ENUMERATION') { // If the capability's Value Type is Enumeration
            var dpi = result[i].enums || result[i].values; // Read "enums", or "values" if "enums" is not there
            console.log(dpi); // The list of supported resolutions.
        } else if (result[i].conType.label === 'TWON_RANGE') { // If the capability's Value Type is Range
            var max = result[i].maxValue;
            var min = result[i].minValue;
            var step = result[i].stepSize;

            console.log("maxValue: " + max); // The maximum value for the resolution.
            console.log("minValue: " + min); // The minimum value for the resolution.
            console.log("stepSize: " + step); // The step size for the resolution.
        } else {
            console.log("Please contact Dynamsoft for help.");
        }
      }
    }   
  },
  function (error) {
    console.log(error);
  }
);
```
