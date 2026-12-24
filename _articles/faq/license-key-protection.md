---
layout: default-layout
noTitleIndex: true
needAutoGenerateSidebar: true
title: The license key is set in JavaScript. How can I protect it?
keywords: Dynamic Web TWAIN, Security, license key protection
breadcrumbText: The license key is set in JavaScript. How can I protect it?
description: The license key is set in JavaScript. How can I protect it?
date: 2021-11-29 18:33:59 +0000
last_modified: 2022-10-21 14:05:54 +0000
---

# Security

## The license key is set in JavaScript. How can I protect it?

If you are using Per Client Device or Per Page license of Dynamic Web TWAIN SDK, your license key corresponds to a <a href="https://www.dynamsoft.com/license-server/docs/about/terms.html#project" target="_blank">project</a> in your organization. The key can be based on the <a href="https://www.dynamsoft.com/license-server/docs/about/terms.html#organizationid" target="_blank">organization ID</a> or on the project ID (previously known as the handshake code). Therefore, you can protect your license by adding security settings to the project in the license portal.

- You can set a <a href="https://www.dynamsoft.com/license-server/docs/about/terms.html#session-password" target="_blank">session password</a>.

- You can add your website domain as a <a href="https://www.dynamsoft.com/license-server/docs/about/terms.html#validation-field" target="_blank">validation field</a>.

If you are using an offline/non-trackable license, you can configure your license to enable domain binding before activating your license. When you do this, you must make sure your application is deployed to the bound domain, otherwise you will receive an error.

> Note - that this is a static characteristic of your application, and it cannot be changed after it's configured.
