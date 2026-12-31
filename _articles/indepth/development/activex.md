---
layout: default-layout
needAutoGenerateSidebar: true
title: Dynamic Web TWAIN SDK Development - About ActiveX
keywords: Dynamic Web TWAIN, Documentation, Development, About ActiveX
breadcrumbText: About ActiveX
description: Dynamic Web TWAIN SDK Documentation About ActiveX Page
---

# ActiveX Migration

> [!NOTE]
> ActiveX support was removed starting in Dynamic Web TWAIN v19.0. This page is archived and should not be used as a current integration guide. This page is retained only as a migration guide for applications using older releases. v19.0 and later require the HTML5 edition and supported modern browsers.

**ActiveX** was a Microsoft technology used in Internet Explorer (IE). Microsoft ended IE 11 support and deprecated ActiveX.

## Historical Information

Dynamic Web TWAIN originally offered an ActiveX edition, but its current HTML5 edition uses WebSocket and HTML5. The ActiveX edition is not available in v19.0 or later.

## Historical IE and ActiveX Support

Microsoft ended support for Internet Explorer 11 and deprecated ActiveX. ActiveX migration information for older Dynamic Web TWAIN releases is available in [How to run Dynamic Web TWAIN ActiveX in Microsoft Edge Internet Explorer mode](/_articles/faq/activeX-in-Edge-IE-mode.md){:target="_blank"}.

## Migrating from ActiveX

Applications that use ActiveX must use a Dynamic Web TWAIN release earlier than v19 or migrate to the HTML5 edition. There is no ActiveX edition in v19.0 or later.

For migration, replace ActiveX-specific integration and browser assumptions with the HTML5 APIs, test the application in a supported modern browser, and update the license and deployed SDK resources. See [the ActiveX migration FAQ](/_articles/faq/activeX-in-Edge-IE-mode.md){:target="_blank"} for legacy release details.

## Move away from ActiveX

If your organization or the end users of your application have decided to abandon the obsolete IE browser and switch to modern browsers like Chrome, Firefox, Edge, etc. You might need to consider moving away from the ActiveX. See below on how to proceed.

### You only have an ActiveX License

In this case, you will need to purchase a new license to use the alternative edition which is the HTML5 edition. If you are using version 12.3.1 and above, you can get an HTML5 edition license for that same version, then just replacing the ActiveX license with the new license would work. Of course, we suggest that you also upgrade to use the latest edition of the SDK to keep up-to-date with the latest improvements. If you decide to upgrade, you may need to modify your code a bit. Contact [Dynamsoft Support](/_articles/about/getsupport.md) if you need help.

If you are using a version older than 12.3.1, an upgrade will be inevitable. Contact [Dynamsoft Support](/_articles/about/getsupport.md) for more information.

### You already have a non-ActiveX license

In this case, if your application already works on non-IE browsers, you can just let your users know that they can make the switch at any time. If your application only uses the ActiveX now, you can test the application in the modern browsers and see if it works (make sure you have the correct license in place). Contact [Dynamsoft Support](/_articles/about/getsupport.md) if you need help.
