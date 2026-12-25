---
layout: default-layout
needAutoGenerateSidebar: true
title: Dynamic Web TWAIN SDK Deployment - Server Deployment
keywords: Dynamic Web TWAIN, Documentation, Deployment, Server
breadcrumbText: Server Deployment
description: Dynamic Web TWAIN SDK Documentation Server Deployment Page
---

# Deploy your application on the server

Once you have finished integrating `Dynamic Web TWAIN` in your application, you can deploy it on your server to test it. As far as `Dynamic Web TWAIN` is concerned, all related files are to be served as static files which makes the deployment very easy.

## How-to

The Resources folder is typically found in the following location after the installation:

- Windows: C:\Program Files (x86)\Dynamsoft\Dynamic Web TWAIN SDK {Version Number}\
- Linux: Within the decompressed file `Dynamic Web TWAIN SDK {Version Number}/`
- macOS: Applications > Dynamsoft > Dynamic Web TWAIN SDK {Version Number}

The deployment of Dynamic Web TWAIN is easy. Simply copy the Resources folder to your web server. Learn more on [Set ResourcesPath](#set-resourcespath)

## Technical details

### Make sure the static files can be served correctly

`Dynamic Web TWAIN` comes with lots of static resource files, for the full list, check out [What are the Resources files](/_articles/faq/what-are-the-resources-files.md). The following table shows each file type and its MIME type which must be configured in your webserver in order for that type of file(s) to be correctly served to the client browsers.

| File Type | MIME Type | Required by |
|:-:|:-:|:-:|
| `.js` | `application/javascript` | All Browsers |
| `.css` | `text/css` | All Browsers |
| `.wasm` | `application/wasm` | [WASM Browsers](/_articles/introduction/system-requirements.md) |
| `.msi` | `application/octet-stream` | [Browsers on Windows](/_articles/introduction/system-requirements.md) |
| `.pkg` | `application/pkg-mac` | [Browsers on macOS](/_articles/introduction/system-requirements.md) |
| `.deb` | `application/x-debian-package` | [Browsers on Linux](/_articles/introduction/system-requirements.md) |
| `.rpm` | `application/x-redhat-package-manager` | [Browsers on Linux](/_articles/introduction/system-requirements.md) |

### Enable HTTPS

If you need to use any of the following features, you must enable HTTPS on the server.

* Upload or Download via SSL
* Any other features that require a secure connection

For how to enable HTTPS, please check out the manual of your webserver.

### Set ResourcesPath

The global API [ `Dynamsoft.DWT.ResourcesPath` ](/_articles/info/api/Dynamsoft_WebTwainEnv.md#resourcespath) sets a relative or absolute path that tells `Dynamic Web TWAIN` where to look for the resources files at runtime. Its default value is `Resources` which means all these files are put in a directory called *Resources* that is in the same location as the web page on which `Dynamic Web TWAIN` is running. This is the simplest situation possible. However, in most cases, it's a lot more complicated and you must make sure the correct value is set.

#### How to know ResourcesPath is wrong

When you set `ResourcesPath` wrong, static files such as `dynamsoft.webtwain.install.js` , `dynamsoft.webtwain.viewer.css` will fail to load and you see 404 errors in the browser console.

#### Change ResourcesPath using an absolute path

If you wish to use an absolute path to include the library, this is supported.

``` html
<script src="https://{your-server}/Resources/dynamsoft.webtwain.initiate.js"></script>
<script src="https://{your-server}/Resources/dynamsoft.webtwain.config.js"></script>
```

#### Change ResourcesPath using a relative path

If you do not wish to use an absolute path, you can [change the reference path](/_articles/faq/change-reference-path.md) to a relative path.

```javascript
Dynamsoft.DWT.ResourcesPath = "New folder/Resources";
```

#### Relocate the folder holding the client installer files

As of DWT 18.4, you can now relocate the folder that houses the Dynamic Web TWAIN Service (formerly known as Dynamsoft Service) installer files to a location outside of the Resources folder.

The below example relocates the Resources folder to a projectfiles folder in the same project, and refers externally to find the client installer files.

```javascript
Dynamsoft.DWT.ResourcesPath = "../projectfiles/DWTResources";
Dynamsoft.DWT.ServiceInstallerLocation = "https://example.com/DWTInstallers";
```
