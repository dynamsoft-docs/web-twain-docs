---
layout: default-layout
noTitleIndex: true
needAutoGenerateSidebar: true
title: How can I save the settings from the scanner's UI and reuse them without opening the UI again?
keywords: Dynamic Web TWAIN, Capture/ Image Source, custom data, custom DS data, scan profile, save scanner settings, GetCustomDSData, SetCustomDSData
breadcrumbText: How can I save the settings from the scanner's UI and reuse them without opening the UI again?
description: How can I save the settings from the scanner's UI to a local file and reuse them for later scans without opening the UI again?
date: 2026-12-25 00:00:00 +0000
last_modified: 2026-12-25 00:00:00 +0000
---

# Capture/Image Source

## How can I save the settings from the scanner's UI and reuse them without opening the UI again?

You can save the settings as custom data source (DS) data, which works like a scanning profile:

1. **Set up once**: open the scanner's UI with [`EnableSourceUI()`](/_articles/info/api/WebTwain_Acquire.md#enablesourceui){:target="_blank"}, then save the settings to a local file with [`GetCustomDSData()`](/_articles/info/api/WebTwain_Acquire.md#getcustomdsdata){:target="_blank"}.
2. **Every later scan**: load the file with [`SetCustomDSData()`](/_articles/info/api/WebTwain_Acquire.md#setcustomdsdata){:target="_blank"}, then scan with `IfShowUI: false`.

This also covers vendor-specific settings that have no direct API in Dynamic Web TWAIN, as long as the scanner driver includes them in its custom DS data.

### Requirements

- The scanner must use a **TWAIN** driver, on Windows or macOS. ICA, SANE, WIA and eSCL are not supported.
- The driver must support custom DS data (`CAP_CUSTOMDSDATA`). To open the UI without scanning, it must also support `CAP_ENABLEDSUIONLY`. If it does not, see [Save the settings after a scan](#save-the-settings-after-a-scan).
- The example uses `GetDevicesAsync()` and `SelectDeviceAsync()`, which require v18.0 or later.

### Example

Before running the code, create the folder used in `PROFILE_PATH` (`C:\ScanProfiles` here) on the end user's computer, and make sure the user can write to it.

```html
<select id="source"></select>
<button onclick="saveSettings()">Set Up Scanner</button>
<button onclick="scanWithSavedSettings()">Scan</button>
<div id="dwtcontrolContainer"></div>

<script type="text/javascript">
    // An absolute path on the end user's computer. Backslashes must be escaped.
    const PROFILE_PATH = "C:\\ScanProfiles\\MyScanner.dat";

    let DWTObject;
    let devices = [];

    Dynamsoft.DWT.RegisterEvent("OnWebTwainReady", async () => {
        DWTObject = Dynamsoft.DWT.GetWebTwain("dwtcontrolContainer");

        try {
            // List TWAIN scanners only, as custom DS data requires a TWAIN driver
            devices = await DWTObject.GetDevicesAsync(
                Dynamsoft.DWT.EnumDWT_DeviceType.TWAINSCANNER |
                Dynamsoft.DWT.EnumDWT_DeviceType.TWAINX64SCANNER
            );
            const select = document.getElementById("source");
            devices.forEach((device, i) => select.add(new Option(device.displayName, i)));
        } catch (e) {
            alert(e.message);
        }
    });

    async function selectScanner() {
        const device = devices[document.getElementById("source").selectedIndex];
        if (!device) {
            throw new Error("No TWAIN scanner is selected.");
        }
        await DWTObject.SelectDeviceAsync(device);
    }

    // Step 1: open the scanner's UI and save the settings to a local file
    async function saveSettings() {
        try {
            await selectScanner();
            await new Promise((resolve, reject) => {
                DWTObject.EnableSourceUI(
                    resolve,
                    (errorCode, errorString) => reject(new Error(errorString))
                );
            });

            if (!DWTObject.GetCustomDSData(PROFILE_PATH)) {
                throw new Error("Failed to save the settings: " + DWTObject.ErrorString);
            }
            alert("Settings saved.");
        } catch (e) {
            alert(e.message);
        } finally {
            await DWTObject.CloseSourceAsync();
        }
    }

    // Step 2: load the saved settings and scan without the scanner's UI
    async function scanWithSavedSettings() {
        try {
            await selectScanner();

            if (!DWTObject.SetCustomDSData(PROFILE_PATH)) {
                throw new Error("Failed to load the settings: " + DWTObject.ErrorString);
            }

            // Do not set Resolution, PixelType, etc. here, as they may override the saved settings
            await DWTObject.AcquireImageAsync({ IfShowUI: false });
        } catch (e) {
            alert(e.message);
        } finally {
            await DWTObject.CloseSourceAsync();
        }
    }
</script>
```

Click **Set Up Scanner** once, choose the settings in the scanner's UI and confirm. After that, click **Scan** to scan with the saved settings, even after the page is reloaded.

### Save the settings after a scan

If the driver cannot open its UI without scanning, `EnableSourceUI()` fails. In this case, do one scan with the UI displayed and save the settings before closing the source. Replace the `EnableSourceUI()` promise in `saveSettings()` with:

```javascript
await DWTObject.AcquireImageAsync({
    IfShowUI: true,
    IfCloseSourceAfterAcquire: false, // Keep the source open so that its settings can be read
});
```

### Store the settings somewhere else

To keep the settings in your own database or in the browser instead of a local file, use [`GetCustomDSDataEx()`](/_articles/info/api/WebTwain_Acquire.md#getcustomdsdataex){:target="_blank"} and [`SetCustomDSDataEx()`](/_articles/info/api/WebTwain_Acquire.md#setcustomdsdataex){:target="_blank"}. They work the same way, but use a base64 string instead of a file path:

```javascript
// Save, after the scanner's UI is closed
const data = DWTObject.GetCustomDSDataEx();
if (!data) {
    throw new Error("Failed to get the settings: " + DWTObject.ErrorString);
}
localStorage.setItem("scanProfile", data);

// Load, before calling AcquireImageAsync()
const savedData = localStorage.getItem("scanProfile");
if (!savedData) {
    throw new Error("No saved settings were found. Set up the scanner first.");
}
if (!DWTObject.SetCustomDSDataEx(savedData)) {
    throw new Error("Failed to load the settings: " + DWTObject.ErrorString);
}
```

To try this approach on Windows, see the [Setting Custom Scanning Data demo](https://demo.dynamsoft.com/web-twain/custom-data){:target="_blank"}.

> [!NOTE]
>
> - The format of the data is defined by the scanner vendor. Use a separate file for each scanner model, and do not edit the file. A profile may also stop working after the driver is updated, in which case save it again.
> - Load the settings each time you select or reopen the scanner, before you start the scan.
> - The file is saved on the computer where the Dynamic Web TWAIN Service is running, not on your web server.

**See also**

- [Can I set scanning settings without using the default scanner's UI?](/_articles/faq/setting-scan-settings-without-ui.md)
- [How can I use a custom capability of my scanner hardware when there is no direct API to set it?](/_articles/faq/custom-capability.md)
