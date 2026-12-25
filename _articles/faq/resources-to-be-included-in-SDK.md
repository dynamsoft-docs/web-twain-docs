---
layout: default-layout
noTitleIndex: true
needAutoGenerateSidebar: true
title: What resources of the SDK should be included in my web application?
keywords: Dynamic Web TWAIN, Project Deployment and End-user Installation, resources
breadcrumbText: What resources of the SDK should be included in my web application?
description: What resources of the SDK should be included in my web application?
date: 2021-12-11 06:47:21 +0000
last_modified: 2026-07-29 08:01:45 +0000
---

View all FAQs about [Project Deployment and End-user Installation](
https://www.dynamsoft.com/web-twain/docs/faq/#project-deployment-and-end-user-installation)

# What resources of the SDK should be included in my web application?

You can include all the files under the Resources folder, but not all are required.

Under the `\addon` folder, you do not need the files for add-ons which are not used by your web application.

Under the `\dist` folder, you can include the installers required per your OS requirements.

Under the `\src` folder, you do not need the wasm files if you are not using camera functionalities. This applies to v18.0 and earlier only, because later versions do not have these files.

For more information, please check [Loading Library Resources](/_articles/general-usage/resource-loading.md#loading-from-official-sdk-package){:target="_blank"}.
