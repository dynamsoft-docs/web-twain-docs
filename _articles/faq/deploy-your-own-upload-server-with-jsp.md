---
layout: default-layout
noTitleIndex: true
needAutoGenerateSidebar: true
title: How to deploy your own upload server with JSP?
keywords: Dynamic Web TWAIN, Document Saving, Upload
breadcrumbText: How to deploy your own upload server with JSP?
description: How to deploy your own upload server with JSP?
date: 2024-06-14 10:24:21 +0000
last_modified: 2024-09-19 08:47:35 +0000
---

# Document Saving

## How to Deploy an Upload Server Using JSP

Dynamic Web TWAIN is a client-side JavaScript SDK. However, it does need to interact with the server when performing operations like uploading and downloading. This article introduces how to deploy an upload server using backend JSP code.<br>

> [!WARNING]
> The server code in the download is a demo for a test machine. Do not put it on a server that others can reach. It accepts every file type, trusts the file name that the client sends, and saves the file in a folder below the server script. Its download and delete code does not check the `ImageName` parameter.
>
> Before production, accept only the file extensions that you need, make each file name on the server, store the files outside the web root, and escape the values that you return. Your application must authenticate each caller and check what the caller may do. [Server-side Scripting](/_articles/general-usage/server-side-scripting.md#how-to-process-uploaded-files) shows upload code that follows these rules.

Please select your frontend language:

<div class="multi-panel-switching-prefix"></div>

- [Javascript](#Javascript)
- [Angular](#Angular)
- [React-Javascript](#React-Javascript)
- [React-TypeScript](#React-TypeScript)
- [Vue-Javascript](#Vue-Javascript)
- [Vue-Typescript](#Vue-Typescript)

<div class="multi-panel-start"></div>

This article assumes that you have downloaded and unzipped this sample: <a href="https://download2.dynamsoft.com/Samples/DWT_OnlineDemo/DynamicWebTWAIN-JavaScript.zip">DynamicWebTWAIN-JavaScript.zip</a>. After unzipping it, the directory structure is shown in the image below.

![Files and folders of the DynamicWebTWAIN-JavaScript sample](/assets/imgs/javascript.png)

<p>Note: The &quot;Sample&quot; directory mentioned in the steps below refers to the &quot;Sample&quot; directory shown in the image.</p>

### Prerequisite:

Please ensure your web server has the Java Development Kit (JDK) installed and supports Java Server Pages (JSP).

### Steps:

<ol>
<li><p>Download the <a href="https://download2.dynamsoft.com/Samples/DWT_onlineDemo/DynamicWebTWAIN-JSP.zip">server-side JSP code</a>, unzip it and copy the aforementioned &quot;Upload&quot; directory to the &quot;Sample&quot; directory. Under the &quot;Upload&quot; root folder, there is a file &quot;SaveToFile.jsp&quot;. This is the backend page that accepts the uploaded data. Then move the &quot;WEB-INF&quot; directory from &quot;Upload&quot; to the &quot;Sample&quot; directory. Tomcat loads the libraries of the page only from the &quot;WEB-INF&quot; directory at the root of the web application.</p>
</li>
<li><p>Set the upload URL. In <code>{path}\Sample\index.html</code>, change the <code>strUploadFileActionPage</code> variable to match the actual path of the upload server you deployed. The sample passes this URL to <a href="https://www.dynamsoft.com/web-twain/docs/info/api/WebTwain_IO.html#httpupload">HTTPUpload()</a>, which accepts both absolute and relative paths.</p>
<p> Refer to the following code snippet:</p>
</li>
</ol>
<pre><code>var strUploadFileActionPage = &quot;http://{server-path}/Sample/Upload/SaveToFile.jsp&quot;;
</code></pre>
<ol start="3">
<li><p>Copy the &quot;Sample&quot; directory to the web server. 
For example, if you are using Tomcat 10.1.16, copy it to &quot;{Tomcat-installed-path}/webapps&quot;.</p>
</li>
<li><p>Restart the web server.</p>
</li>
<li><p>Navigate to <code>http://{server-path}/Sample/index.html</code> in your browser to access the sample.</p>
</li>
</ol>
<div class="multi-panel-end"></div>

<div class="multi-panel-start"></div>

This article assumes that you have downloaded and unzipped this sample: <a href="https://download2.dynamsoft.com/Samples/DWT_OnlineDemo/DynamicWebTWAIN-Angular.zip">DynamicWebTWAIN-Angular.zip</a>. After unzipping it, the directory structure is shown in the image below.

![Files and folders of the DynamicWebTWAIN-Angular sample](/assets/imgs/angular.png)

<p>Note: The &quot;Sample&quot; directory mentioned in the steps below refers to the &quot;Sample&quot; directory shown in the image.</p>

### Prerequisite:

<ol>
<li><p>Please ensure that Node.js v22.12.0 or later is installed.</p>
</li>
<li><p>Please ensure your web server has the Java Development Kit (JDK) installed and supports Java Server Pages (JSP).</p>
</li>
</ol>

### Steps:

<ol>
<li><p>Download the <a href="https://download2.dynamsoft.com/Samples/DWT_onlineDemo/DynamicWebTWAIN-JSP.zip">server-side JSP code</a>, unzip it and copy the &quot;Upload&quot; directory to the &quot;Sample\src\public&quot; directory. Under the &quot;Upload&quot; folder, there is a file &quot;SaveToFile.jsp&quot;. This is the backend page that accepts the uploaded data. Then move the &quot;WEB-INF&quot; directory from &quot;Upload&quot; to the &quot;Sample\src\public&quot; directory. Tomcat loads the libraries of the page only from the &quot;WEB-INF&quot; directory at the root of the web application.</p>
</li>
<li><p>Set the upload URL. In <code>{path}\Sample\src\app\environments\environment.ts</code>, change the <code>uploadTargetURL</code> value to match the actual path of the upload server you deployed. The sample passes this URL to <a href="https://www.dynamsoft.com/web-twain/docs/info/api/WebTwain_IO.html#httpupload">HTTPUpload()</a>, which accepts both absolute and relative paths.</p>
<p> Refer to the following code snippet:</p>
</li>
</ol>
<pre><code>uploadTargetURL: 'http://{server-path}/dist/Upload/SaveToFile.jsp'
</code></pre>
<ol start="3">
<li><p>Build the client-side project</p>
<p> Open your terminal or Command Prompt and execute the following three commands to build the project:</p>
<p> 1). Navigate to the Sample directory: </p>
<pre><code>cd [path]/Sample
</code></pre>
<p> 2). Install the dependencies: </p>
<pre><code>npm install
</code></pre>
<p> 3). Build the project:</p>
<pre><code>npm run build
</code></pre>
</li>
<li><p>Copy the &quot;Sample/dist&quot; directory to the web server. 
For example, if you are using Tomcat 10.1.16, copy it to &quot;{Tomcat-installed-path}/webapps&quot;.</p>
</li>
<li><p>Restart the web server.</p>
</li>
<li><p>Navigate to <code>http://{server-path}/dist/index.html</code> in your browser to access the sample.</p>
</li>
</ol>

<div class="multi-panel-end"></div>

<div class="multi-panel-start"></div>

This article assumes that you have downloaded and unzipped this sample: <a href="https://download2.dynamsoft.com/Samples/DWT_OnlineDemo/DynamicWebTWAIN-React-JavaScript.zip">DynamicWebTWAIN-React-JavaScript.zip</a>. After unzipping it, the directory structure is shown in the image below.

![Files and folders of the DynamicWebTWAIN-React-JavaScript sample](/assets/imgs/react.png)

<p>Note: The &quot;Sample&quot; directory mentioned in the steps below refers to the &quot;Sample&quot; directory shown in the image.</p>

### Prerequisite:

<ol>
<li><p>Please ensure that Node.js v22.12.0 or later is installed.</p>
</li>
<li><p>Please ensure your web server has the Java Development Kit (JDK) installed and supports Java Server Pages (JSP).</p>
</li>
</ol>

### Steps:

<ol>
<li><p>Download the <a href="https://download2.dynamsoft.com/Samples/DWT_onlineDemo/DynamicWebTWAIN-JSP.zip">server-side JSP code</a>, unzip it and copy the &quot;Upload&quot; directory to the &quot;Sample\public&quot; directory. Under the &quot;Upload&quot; folder, there is a file &quot;SaveToFile.jsp&quot;. This is the backend page that accepts the uploaded data. Then move the &quot;WEB-INF&quot; directory from &quot;Upload&quot; to the &quot;Sample\public&quot; directory. Tomcat loads the libraries of the page only from the &quot;WEB-INF&quot; directory at the root of the web application.</p>
</li>
<li><p>Set the upload URL. In <code>{path}\Sample\src\environments\environment.js</code>, change the <code>uploadTargetURL</code> value to match the actual path of the upload server you deployed. The sample passes this URL to <a href="https://www.dynamsoft.com/web-twain/docs/info/api/WebTwain_IO.html#httpupload">HTTPUpload()</a>, which accepts both absolute and relative paths.</p>
<p> Refer to the following code snippet:</p>
</li>
</ol>
<pre><code>uploadTargetURL: 'http://{server-path}/dist/Upload/SaveToFile.jsp'
</code></pre>
<ol start="3">
<li><p>Build the client-side project</p>
<p> Open your terminal or Command Prompt and execute the following three commands to build the project:</p>
<p> 1). Navigate to the Sample directory: </p>
<pre><code>cd [path]/Sample
</code></pre>
<p> 2). Install the dependencies: </p>
<pre><code>npm install
</code></pre>
<p> 3). Build the project:</p>
<pre><code>npm run build
</code></pre>
</li>
<li><p>Copy the &quot;Sample/dist&quot; directory to the web server. 
For example, if you are using Tomcat 10.1.16, copy it to &quot;{Tomcat-installed-path}/webapps&quot;.</p>
</li>
<li><p>Restart the web server.</p>
</li>
<li><p>Navigate to <code>http://{server-path}/dist/index.html</code> in your browser to access the sample.</p>
</li>
</ol>

<div class="multi-panel-end"></div>

<div class="multi-panel-start"></div>

This article assumes that you have downloaded and unzipped this sample: <a href="https://download2.dynamsoft.com/Samples/DWT_OnlineDemo/DynamicWebTWAIN-React-TypeScript.zip">DynamicWebTWAIN-React-TypeScript.zip</a>. After unzipping it, the directory structure is shown in the image below.

![Files and folders of the DynamicWebTWAIN-React-TypeScript sample](/assets/imgs/react-typescript.png)

<p>Note: The &quot;Sample&quot; directory mentioned in the steps below refers to the &quot;Sample&quot; directory shown in the image.</p>

### Prerequisite:

<ol>
<li><p>Please ensure that Node.js is installed. The recommended version is v20.13.1.</p>
</li>
<li><p>Please ensure your web server has the Java Development Kit (JDK) installed and supports Java Server Pages (JSP).</p>
</li>
</ol>

### Steps:

<ol>
<li><p>Download the <a href="https://download2.dynamsoft.com/Samples/DWT_onlineDemo/DynamicWebTWAIN-JSP.zip">server-side JSP code</a>, unzip it and copy the &quot;Upload&quot; directory to the &quot;Sample\public&quot; directory. Under the &quot;Upload&quot; folder, there is a file &quot;SaveToFile.jsp&quot;. This is the backend page that accepts the uploaded data. Then move the &quot;WEB-INF&quot; directory from &quot;Upload&quot; to the &quot;Sample\public&quot; directory. Tomcat loads the libraries of the page only from the &quot;WEB-INF&quot; directory at the root of the web application.</p>
</li>
<li><p>Set the upload URL. In <code>{path}\Sample\src\environments\environment.tsx</code>, change the <code>uploadTargetURL</code> value to match the actual path of the upload server you deployed. The sample passes this URL to <a href="https://www.dynamsoft.com/web-twain/docs/info/api/WebTwain_IO.html#httpupload">HTTPUpload()</a>, which accepts both absolute and relative paths.</p>
<p> Refer to the following code snippet:</p>
</li>
</ol>
<pre><code>uploadTargetURL: 'http://{server-path}/dist/Upload/SaveToFile.jsp'
</code></pre>
<ol start="3">
<li><p>Build the client-side project</p>
<p> Open your terminal or Command Prompt and execute the following three commands to build the project:</p>
<p> 1). Navigate to the Sample directory: </p>
<pre><code>cd [path]/Sample
</code></pre>
<p> 2). Install the dependencies: </p>
<pre><code>npm install
</code></pre>
<p> 3). Build the project:</p>
<pre><code>npm run build
</code></pre>
</li>
<li><p>Copy the &quot;Sample/dist&quot; directory to the web server. 
For example, if you are using Tomcat 10.1.16, copy it to &quot;{Tomcat-installed-path}/webapps&quot;.</p>
</li>
<li><p>Restart the web server.</p>
</li>
<li><p>Navigate to <code>http://{server-path}/dist/index.html</code> in your browser to access the sample.</p>
</li>
</ol>

<div class="multi-panel-end"></div>

<div class="multi-panel-start"></div>

This article assumes that you have downloaded and unzipped this sample: <a href="https://download2.dynamsoft.com/Samples/DWT_OnlineDemo/DynamicWebTWAIN-Vue-JavaScript.zip">DynamicWebTWAIN-Vue-JavaScript.zip</a>. After unzipping it, the directory structure is shown in the image below.

![Files and folders of the DynamicWebTWAIN-Vue-JavaScript sample](/assets/imgs/vue.png)

<p>Note: The &quot;Sample&quot; directory mentioned in the steps below refers to the &quot;Sample&quot; directory shown in the image.</p>

### Prerequisite:

<ol>
<li><p>Please ensure that Node.js is installed. The recommended version is v20.13.1.</p>
</li>
<li><p>Please ensure your web server has the Java Development Kit (JDK) installed and supports Java Server Pages (JSP).</p>
</li>
</ol>

### Steps:

<ol>
<li><p>Download the <a href="https://download2.dynamsoft.com/Samples/DWT_onlineDemo/DynamicWebTWAIN-JSP.zip">server-side JSP code</a>, unzip it and copy the &quot;Upload&quot; directory to the &quot;Sample\public&quot; directory. Under the &quot;Upload&quot; folder, there is a file &quot;SaveToFile.jsp&quot;. This is the backend page that accepts the uploaded data. Then move the &quot;WEB-INF&quot; directory from &quot;Upload&quot; to the &quot;Sample\public&quot; directory. Tomcat loads the libraries of the page only from the &quot;WEB-INF&quot; directory at the root of the web application.</p>
</li>
<li><p>Set the upload URL. In <code>{path}\Sample\src\environments\environment.js</code>, change the <code>uploadTargetURL</code> value to match the actual path of the upload server you deployed. The sample passes this URL to <a href="https://www.dynamsoft.com/web-twain/docs/info/api/WebTwain_IO.html#httpupload">HTTPUpload()</a>, which accepts both absolute and relative paths.</p>
<p> Refer to the following code snippet:</p>
</li>
</ol>
<pre><code>uploadTargetURL: 'http://{server-path}/dist/Upload/SaveToFile.jsp'
</code></pre>
<ol start="3">
<li><p>Build the client-side project</p>
<p> Open your terminal or Command Prompt and execute the following three commands to build the project:</p>
<p> 1). Navigate to the Sample directory: </p>
<pre><code>cd [path]/Sample
</code></pre>
<p> 2). Install the dependencies: </p>
<pre><code>npm install
</code></pre>
<p> 3). Build the project:</p>
<pre><code>npm run build
</code></pre>
</li>
<li><p>Copy the &quot;Sample/dist&quot; directory to the web server. 
For example, if you are using Tomcat 10.1.16, copy it to &quot;{Tomcat-installed-path}/webapps&quot;.</p>
</li>
<li><p>Restart the web server.</p>
</li>
<li><p>Navigate to <code>http://{server-path}/dist/index.html</code> in your browser to access the sample.</p>
</li>
</ol>

<div class="multi-panel-end"></div>

<div class="multi-panel-start"></div>

This article assumes that you have downloaded and unzipped this sample: <a href="https://download2.dynamsoft.com/Samples/DWT_OnlineDemo/DynamicWebTWAIN-Vue-TypeScript.zip">DynamicWebTWAIN-Vue-TypeScript.zip</a>. After unzipping it, the directory structure is shown in the image below.

![Files and folders of the DynamicWebTWAIN-Vue-TypeScript sample](/assets/imgs/vue-typescript.png)

<p>Note: The &quot;Sample&quot; directory mentioned in the steps below refers to the &quot;Sample&quot; directory shown in the image.</p>

### Prerequisite:

<ol>
<li><p>Please ensure that Node.js is installed. The recommended version is v20.13.1.</p>
</li>
<li><p>Please ensure your web server has the Java Development Kit (JDK) installed and supports Java Server Pages (JSP).</p>
</li>
</ol>

### Steps:

<ol>
<li><p>Download the <a href="https://download2.dynamsoft.com/Samples/DWT_onlineDemo/DynamicWebTWAIN-JSP.zip">server-side JSP code</a>, unzip it and copy the &quot;Upload&quot; directory to the &quot;Sample\public&quot; directory. Under the &quot;Upload&quot; folder, there is a file &quot;SaveToFile.jsp&quot;. This is the backend page that accepts the uploaded data. Then move the &quot;WEB-INF&quot; directory from &quot;Upload&quot; to the &quot;Sample\public&quot; directory. Tomcat loads the libraries of the page only from the &quot;WEB-INF&quot; directory at the root of the web application.</p>
</li>
<li><p>Set the upload URL. In <code>{path}\Sample\src\environments\environment.ts</code>, change the <code>uploadTargetURL</code> value to match the actual path of the upload server you deployed. The sample passes this URL to <a href="https://www.dynamsoft.com/web-twain/docs/info/api/WebTwain_IO.html#httpupload">HTTPUpload()</a>, which accepts both absolute and relative paths.</p>
<p> Refer to the following code snippet:</p>
</li>
</ol>
<pre><code>uploadTargetURL: 'http://{server-path}/dist/Upload/SaveToFile.jsp'
</code></pre>
<ol start="3">
<li><p>Build the client-side project</p>
<p> Open your terminal or Command Prompt and execute the following three commands to build the project:</p>
<p> 1). Navigate to the Sample directory: </p>
<pre><code>cd [path]/Sample
</code></pre>
<p> 2). Install the dependencies: </p>
<pre><code>npm install
</code></pre>
<p> 3). Build the project:</p>
<pre><code>npm run build
</code></pre>
</li>
<li><p>Copy the &quot;Sample/dist&quot; directory to the web server. 
For example, if you are using Tomcat 10.1.16, copy it to &quot;{Tomcat-installed-path}/webapps&quot;.</p>
</li>
<li><p>Restart the web server.</p>
</li>
<li><p>Navigate to <code>http://{server-path}/dist/index.html</code> in your browser to access the sample.</p>
</li>
</ol>

<div class="multi-panel-end"></div>

<div class="multi-panel-switching-end"></div>

### Online Demo

<p><a href="https://demo.dynamsoft.com/web-twain/">https://demo.dynamsoft.com/web-twain/</a></p>