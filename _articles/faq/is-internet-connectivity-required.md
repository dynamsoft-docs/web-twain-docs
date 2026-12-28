---
layout: default-layout
noTitleIndex: true
needAutoGenerateSidebar: true
title: Is internet connectivity required to use all licenses?
keywords: Dynamic Web TWAIN, Licensing and Purchase, difference, service, webassembly
breadcrumbText: Is internet connectivity required to use all licenses?
description: Is internet connectivity required to use all licenses?
date: 2021-12-04 02:34:30 +0000
last_modified: 2026-12-28 00:00:00 +0000
---

# Licensing and Purchase

## Is internet connectivity required to use all licenses?

No it is not mandatory, but different licensing options leverage different techniques.
Generally, you need to use a license server program to distribute your purchased license seats to specified devices.

Option #1: Connect to a license server hosted by Dynamsoft
- Dynamsoft has the license server hosted on Amazon's AWS. If your device can connect to the internet, you can easily license your devices this way. <a href="https://www.dynamsoft.com/license-tracking/docs/dshosting/index.html" target="_blank">More Detail ></a>

Option #2: Host the license server program on your own server machine
- By hosting the license server internally, all your devices can get licensed via your intranet. This is suggested if you don't allow internet connection of your devices. <a href="https://www.dynamsoft.com/license-tracking/docs/selfhosting/index.html" target="_blank">More Detail ></a>

Option #3: Discuss custom licensing with Dynamsoft
- If neither of the above options is desired, we can also provide a non-tracking offline license with a trust-based agreement signed by both parties. Please <a href="https://www.dynamsoft.com/company/contact/" target="_blank">contact us</a> to discuss it.

All Dynamsoft products, including Dynamsoft Document Viewer (a separate product), support offline and self-hosted licenses. These options allow licensing without contacting Dynamsoft's servers. For a fully disconnected deployment, SDK resources and any upload/download endpoints must also be hosted within your network. For details and pricing, contact <a href="mailto:sales@dynamsoft.com">sales@dynamsoft.com</a>.
