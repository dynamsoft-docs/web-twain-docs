---
layout: default-layout
noTitleIndex: true
needAutoGenerateSidebar: true
title: The connection with the server was terminated abnormally
keywords: Dynamic Web TWAIN, Error Troubleshooting
breadcrumbText: The connection with the server was terminated abnormally
description: The connection with the server was terminated abnormally
date: 2021-07-14 18:55:57 +0000
last_modified: 2026-07-30 09:02:54 +0000
---

# Error Troubleshooting

## The connection with the server was terminated abnormally

### Symptom

When you upload images from Dynamic Web TWAIN's buffer, you may receive the following error message returned by the ErrorString property:

![Message box with the text "The connection with the server was terminated abnormally"](/assets/imgs/terminated-abnormally.png)

### Cause

1. The problem may occur when a connection with the server is not available.
2. The size of images you are going to upload goes beyond the maximum transferable data size which is defined by the server.

### Solution

1. Please make sure the address of the server is available. To check this, you can ping the address from a client machine.
   Note: Both the machine name and the IP address of the server can be used for the HTTP Upload method.

2. Please make sure you specify the correct port. The default port is 80 for HTTP and 443 for HTTPS. If you are using another port, please use HTTPPort to specify it in code.
   We recommend you get the Port and Server values this way:

    ```javascript
    strHTTPServer = location.hostname;
    DWTObject.IfSSL = location.protocol == "https:";
    DWTObject.HTTPPort = location.port == "" ? (DWTObject.IfSSL ? 443 : 80) : Number(location.port);
    ```

3. Please reset the maximum transferable data size:

    - If you are using ASP.NET, you can change the value at the following line in the Web.Config file.

    ```xml
    <httpRuntime maxRequestLength="1000000" /> <!-- You can change the value by yourself. -->
    ```

    - If you are using PHP, you can change the values at the following lines in the php.ini file. `post_max_size` must be larger than `upload_max_filesize`.

    ```ini
    upload_max_filesize = 50M ; You can change the value by yourself.
    post_max_size = 60M
    ```

    - If you are using ASP

        Scenario #1: using ASP on IIS 6:

            1. Start -> Run, type cmd.
            2. Go to C:\Inetpub\AdminScripts by typing: cd C:\Inetpub\AdminScripts
            3. To view max request entity allowed: cscript adsutil.vbs get w3svc/AspMaxRequestEntityAllowed
            4. To set max request entity allowed: cscript adsutil.vbs set w3svc/AspMaxRequestEntityAllowed 1000000 (You can change the value by yourself.)

        Scenario #2: using ASP on IIS 7:

            1. Start -> Run , type InetMgr to open IIS 7 Manager
            2. {Your WebSite} -> Feature View -> ASP -> Limit Properties
            3. Set a bigger value for Maximum Requesting Entity Body Limit, like "1000000"
