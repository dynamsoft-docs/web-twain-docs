---
layout: default-layout
needAutoGenerateSidebar: true
title: Dynamic Web TWAIN SDK Basics - Showing the Image Editor
keywords: Dynamic Web TWAIN, Documentation, development, guide, development guide, basic, basic guide, image editor, thumbnail viewer, UI
breadcrumbText: Showing the Image Editor
description: Dynamic Web TWAIN SDK General Usage Guide - Showing the Image Editor
---

# Showing the Image Editor

> Prerequisite: [DWT Initialization](/_articles/general-usage/initialization.md)<br/>
> Prerequisite: [Configuring the Viewer](/_articles/general-usage/viewer-configuration.md)

DWT has a built-in image editor, with a toolbar to scan, load, rotate, and crop images. This guide shows how to put the image editor beside the thumbnail viewer in a page.

## Sample Code

This page shows the thumbnails on the left, and the image editor in the remaining space. Replace `YOUR-LICENSE-KEY` with your [license key](/_articles/general-usage/license.md).

```html
<!DOCTYPE html>
<html>
    <head>
        <!-- Load resources from jsDelivr CDN -->
        <script src="https://cdn.jsdelivr.net/npm/dwt@19.5.2/dist/dynamsoft.webtwain.min.js"></script>
        <style>
            body { margin: 0; display: flex; height: 100vh; }
            #thumbnails { width: 160px; }
            #imageEditor { flex: 1; min-width: 0; }
        </style>
    </head>

    <body>
        <div id="thumbnails"></div> <!-- The div for the Viewer, which contains the thumbnail viewer -->
        <div id="imageEditor"></div> <!-- The div for the image editor -->
        <script>
            Dynamsoft.DWT.ProductKey = "YOUR-LICENSE-KEY"; // Add product key here
            Dynamsoft.DWT.ResourcesPath = "https://cdn.jsdelivr.net/npm/dwt@19.5.2/dist"; // Load supporting resources from here
            Dynamsoft.DWT.ServiceInstallerLocation = "https://unpkg.com/dwt@19.5.2/dist/dist"; // Set the service installers' location

            // Prevent DWT from creating a default WebTwain instance
            Dynamsoft.DWT.AutoLoad = false;
            Dynamsoft.DWT.Containers = [];

            Dynamsoft.DWT.CreateDWTObjectEx({
                    WebTwainId: "dwtId" // Identifier for WebTwain instance
                },
                function (DWTObject) {
                    // Create a Viewer that shows only thumbnails
                    DWTObject.Viewer.bind(document.getElementById("thumbnails"));
                    DWTObject.Viewer.width = 160;
                    DWTObject.Viewer.height = "100%";
                    let thumbnailViewer = DWTObject.Viewer.createThumbnailViewer({
                        location: "left",
                        size: "100%"
                    });
                    thumbnailViewer.show();
                    DWTObject.Viewer.show();

                    // Create the image editor in its own div
                    let imageEditor = DWTObject.Viewer.createImageEditor({
                        element: document.getElementById("imageEditor")
                    });
                    imageEditor.show();
                },
                function (err) {
                    console.log(err);
                }
            );
        </script>
    </body>
</html>
```

To add images, click the **Acquire new Image(s)** or **Load local Image(s)** button in the toolbar of the image editor.

APIs used:

- [`Dynamsoft.DWT.CreateDWTObjectEx()`](/_articles/info/api/Dynamsoft_WebTwainEnv.md#createdwtobjectex)
- [`Viewer.bind()`](/_articles/info/api/WebTwain_Viewer.md#bind)
- [`Viewer.width`](/_articles/info/api/WebTwain_Viewer.md#width)
- [`Viewer.height`](/_articles/info/api/WebTwain_Viewer.md#height)
- [`Viewer.show()`](/_articles/info/api/WebTwain_Viewer.md#show)
- [`Viewer.createThumbnailViewer()`](/_articles/info/api/WebTwain_Viewer.md#createthumbnailviewer)
- [`ThumbnailViewerSettings`](/_articles/info/api/interfaces.md#thumbnailviewersettings): `location` and `size`
- [`ThumbnailViewer`](/_articles/info/api/interfaces.md#thumbnailviewer): `show()`
- [`Viewer.createImageEditor()`](/_articles/info/api/WebTwain_Viewer.md#createimageeditor)
- [`EditorSettings`](/_articles/info/api/interfaces.md#editorsettings): `element`
- [`ImageEditor`](/_articles/info/api/interfaces.md#imageeditor): `show()`

## Explanation

### Placing the Image Editor

The `element` setting of [`createImageEditor()`](/_articles/info/api/WebTwain_Viewer.md#createimageeditor) is the HTML element that holds the image editor. If you do not set `element`, the image editor covers the whole page, including the thumbnails.

By default, the `width` and `height` settings are `"100%"`, so the image editor fills its `<div>`.

### Placing the Thumbnail Viewer

The thumbnail viewer is a part of the `Viewer`, so you must bind the `Viewer` to an element first. By default, the thumbnail viewer takes 30% of the `Viewer`. With `size: "100%"`, it fills the `Viewer`, so the `Viewer` shows only thumbnails.

### Showing Each Viewer

The thumbnail viewer, the `Viewer`, and the image editor each have their own `show()` method. `createImageEditor()` only creates the image editor, which stays hidden until you call its `show()` method. Call `show()` for all three.

## Customizing the Image Editor

To change the button titles, the visible buttons, the dialog text, or the colors, see [Can I customize UI elements of the built-in image editor?](/_articles/faq/customize-ui-elements-of-image-editor.md). For all settings, see [`EditorSettings`](/_articles/info/api/interfaces.md#editorsettings).
