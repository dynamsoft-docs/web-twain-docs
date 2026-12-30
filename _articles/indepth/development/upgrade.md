---
layout: default-layout
needAutoGenerateSidebar: true
noTitleIndex: true
title: Dynamic Web TWAIN SDK Development - Upgrade Guide
keywords: Dynamic Web TWAIN, Documentation, Development, Upgrade Guide
breadcrumbText: Upgrade Guide
description: Dynamic Web TWAIN SDK Documentation Upgrade Guide Page
---

# Upgrade

This upgrade section talks about how to upgrade Dynamic Web TWAIN to a newer version. 

## How to upgrade

You can follow the steps below to upgrade Dynamic Web TWAIN:

1. Back up your current copy of `dynamsoft.webtwain.config.js`.

2. On your development machine, uninstall the old version of Dynamic Web TWAIN and install the new one.

3. Get the new **Resources** folder under the installation folder of Dynamic Web TWAIN and update the folder in your application. Use your original `dynamsoft.webtwain.config.js` if you want to keep the old settings. 

    Typical paths of Dynamic Web TWAIN folder:

   * **Windows**: `C:\Program Files (x86)\Dynamsoft\Dynamic Web TWAIN SDK {Version Number}\`
   * **macOS**: `Applications > Dynamsoft > Dynamic Web TWAIN SDK {Version Number}`

4. Make necessary updates to the related code.

    If you get a new **license key** for the new version, you may follow the steps in [License](/_articles/general-usage/license.md) to update it.
 
    For changes in the new version, you can check the [Release Notes](/_articles/info/schedule/Stable.md) and [Deprecations](/_articles/info/schedule/deprecated.md).

    > Note: Please be aware of the following namespace changes introduced in v17.0:

    > | v17.0+ |v16.2- |
    > |:-|:-|
    > |`Dynamsoft.DWT` |`Dynamsoft.WebTwainEnv`|
    > |`Dynamsoft.DWT.EnumDWT_` |`Dynamsoft.EnumDWT_`|
    > |`Dynamsoft.DBR.EnumBarcodeFormat` |`Dynamsoft.EnumBarcodeFormat`|

    When upgrading from v18 to v19, migrate any ActiveX integration to the HTML5 edition. Support for Android was discontinued in v19.0. Review the [Release Notes](/_articles/info/schedule/Stable.md) and [Deprecations](/_articles/info/schedule/deprecated.md), and test scanning, file loading, and uploading after the upgrade.

5. Deploy the new version files to your server and test. 

Beginning with Dynamic Web TWAIN v16.0, the Dynamic Web TWAIN Service (formerly known as Dynamsoft Service) is backward compatible within the same major version. Starting with v19.4, the 19.x Service installers for Windows, macOS, and Linux also include 18.x resources, so the Service can run 18.x applications without a separate installation.

- If the installed Service is [compatible with the upgraded application](/_articles/faq/service-backward-compatibility.md), end users do not need to reinstall it.
- If the Service is missing or incompatible, end users need to [install a compatible version](/_articles/extended-usage/dynamsoft-service-configuration.md#installation-of-dynamic-web-twain-service).

## Update `dwt` package

If your application uses a framework or library like Angular, React, Vue, etc. and uses the `dwt` package, you can just install the new version of Dynamic Web TWAIN to replace the old one. For example:

> Note: the `@types/dwt` package is no longer used, and types are now included within the `dwt` package itself as of [version 17.0](/_articles/info/schedule/Stable.md#17004202021).

For npm:

``` cmd
npm install dwt@19.5.2
```

For Yarn:

``` cmd
yarn add dwt@19.5.2
```