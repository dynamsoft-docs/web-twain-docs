---
layout: default-layout
noTitleIndex: true
needAutoGenerateSidebar: true
title: How to deploy your own upload server with Node.js?
keywords: Dynamic Web TWAIN, Document Saving, Upload
breadcrumbText: How to deploy your own upload server with Node.js?
description: How to deploy your own upload server with Node.js?
date: 2024-06-14 10:24:21 +0000
last_modified: 2024-09-19 08:47:35 +0000
---

# Document Saving

## How to Deploy an Upload Server Using Node.js

Dynamic Web TWAIN is a client-side JavaScript SDK. However, it does need to interact with the server when performing operations like uploading and downloading. This article introduces how to deploy an upload server using backend Node.js code.<br>

> [!WARNING]
> The server code in the download is a demo for a test machine. Do not put it on a server that others can reach. It accepts every file type, trusts the file name that the client sends, and saves the file in a folder below the server script. Its download and delete code does not check the `ImageName` parameter. The server also serves its own directory, which holds its source code and the uploaded files, and it allows requests from every origin.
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

Please ensure that Node.js is installed. The recommended version is v20.13.1.

### Steps:

<ol>
<li><p>Download the <a href="https://download2.dynamsoft.com/Samples/DWT_onlineDemo/DynamicWebTWAIN-nodejs.zip">server-side Node.js code</a>, unzip it. Under the &quot;Upload&quot; folder, there is a file &quot;server.js&quot;. This is the backend page that accepts the uploaded data. </p>
</li>
<li><p>Run the server-side project</p>
<p> Open your terminal or Command Prompt and execute the following three commands to start the project:</p>
<p> 1). Navigate to the server-side Sample directory: </p>
<pre><code>cd [path]/Upload
</code></pre>
<p> 2). Install the dependencies: </p>
<pre><code>npm install
</code></pre>
<p> 3). Run the application:</p>
<pre><code>npm start
</code></pre>
</li>
<li><p>Set the upload URL. In <code>{path}\Sample\index.html</code>, change the <code>strUploadFileActionPage</code> variable to match the actual path of the upload server you deployed. The sample passes this URL to <a href="https://www.dynamsoft.com/web-twain/docs/info/api/WebTwain_IO.html#httpupload">HTTPUpload()</a>, which accepts both absolute and relative paths.</p>
<p> Refer to the following code snippet:</p>
</li>
</ol>
<pre><code>var strUploadFileActionPage = &quot;http://localhost:2020/Upload&quot;;
</code></pre>
<ol start="4">
<li><p>Copy the &quot;Sample&quot; directory to the web server. </p>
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

Please ensure that Node.js v22.12.0 or later is installed.

### Steps:

<ol>
<li><p>Download the <a href="https://download2.dynamsoft.com/Samples/DWT_onlineDemo/DynamicWebTWAIN-nodejs.zip">server-side Node.js code</a>, unzip it. Under the &quot;Upload&quot; folder, there is a file &quot;server.js&quot;. This is the backend page that accepts the uploaded data. </p>
</li>
<li><p>Run the server-side project</p>
<p> Open your terminal or Command Prompt and execute the following three commands to start the project:</p>
<p> 1). Navigate to the server-side Sample directory: </p>
<pre><code>cd [path]/Upload
</code></pre>
<p> 2). Install the dependencies: </p>
<pre><code>npm install
</code></pre>
<p> 3). Run the application:</p>
<pre><code>npm start
</code></pre>
</li>
<li><p>Set the upload URL. In <code>{path}\Sample\src\app\environments\environment.ts</code>, change the <code>uploadTargetURL</code> value to match the actual path of the upload server you deployed. The sample passes this URL to <a href="https://www.dynamsoft.com/web-twain/docs/info/api/WebTwain_IO.html#httpupload">HTTPUpload()</a>, which accepts both absolute and relative paths.</p>
<p> Refer to the following code snippet:</p>
</li>
</ol>
<pre><code>uploadTargetURL: 'http://localhost:2020/Upload'
</code></pre>
<ol start="4">
<li><p>Run the client-side project</p>
<p> Open your terminal or Command Prompt and execute the following three commands to start the project:</p>
<p> 1). Navigate to the Sample directory: </p>
<pre><code>cd [path]/Sample
</code></pre>
<p> 2). Install the dependencies: </p>
<pre><code>npm install
</code></pre>
<p> 3). Run the application:</p>
<pre><code>npm start
</code></pre>
</li>
<li><p>Navigate to <code>http://localhost:4200</code> in your browser to launch the sample.</p>
</li>
</ol>

<div class="multi-panel-end"></div>

<div class="multi-panel-start"></div>

This article assumes that you have downloaded and unzipped this sample: <a href="https://download2.dynamsoft.com/Samples/DWT_OnlineDemo/DynamicWebTWAIN-React-JavaScript.zip">DynamicWebTWAIN-React-JavaScript.zip</a>. After unzipping it, the directory structure is shown in the image below.

![Files and folders of the DynamicWebTWAIN-React-JavaScript sample](/assets/imgs/react.png)

<p>Note: The &quot;Sample&quot; directory mentioned in the steps below refers to the &quot;Sample&quot; directory shown in the image.</p>

### Prerequisite:

Please ensure that Node.js v22.12.0 or later is installed.

### Steps:

<ol>
<li><p>Download the <a href="https://download2.dynamsoft.com/Samples/DWT_onlineDemo/DynamicWebTWAIN-nodejs.zip">server-side Node.js code</a>, unzip it. Under the &quot;Upload&quot; folder, there is a file &quot;server.js&quot;. This is the backend page that accepts the uploaded data. </p>
</li>
<li><p>Run the server-side project</p>
<p> Open your terminal or Command Prompt and execute the following three commands to start the project:</p>
<p> 1). Navigate to the server-side Sample directory: </p>
<pre><code>cd [path]/Upload
</code></pre>
<p> 2). Install the dependencies: </p>
<pre><code>npm install
</code></pre>
<p> 3). Run the application:</p>
<pre><code>npm start
</code></pre>
</li>
<li><p>Set the upload URL. In <code>{path}\Sample\src\environments\environment.js</code>, change the <code>uploadTargetURL</code> value to match the actual path of the upload server you deployed. The sample passes this URL to <a href="https://www.dynamsoft.com/web-twain/docs/info/api/WebTwain_IO.html#httpupload">HTTPUpload()</a>, which accepts both absolute and relative paths.</p>
<p> Refer to the following code snippet:</p>
</li>
</ol>
<pre><code>uploadTargetURL: 'http://localhost:2020/Upload'
</code></pre>
<ol start="4">
<li><p>Run the client-side project</p>
<p> Open your terminal or Command Prompt and execute the following three commands to start the project:</p>
<p> 1). Navigate to the Sample directory: </p>
<pre><code>cd [path]/Sample
</code></pre>
<p> 2). Install the dependencies: </p>
<pre><code>npm install
</code></pre>
<p> 3). Run the application:</p>
<pre><code>npm start
</code></pre>
</li>
<li><p>Navigate to <code>http://localhost:4200</code> in your browser to launch the sample.</p>
</li>
</ol>

<div class="multi-panel-end"></div>

<div class="multi-panel-start"></div>

This article assumes that you have downloaded and unzipped this sample: <a href="https://download2.dynamsoft.com/Samples/DWT_OnlineDemo/DynamicWebTWAIN-React-TypeScript.zip">DynamicWebTWAIN-React-TypeScript.zip</a>. After unzipping it, the directory structure is shown in the image below.

![Files and folders of the DynamicWebTWAIN-React-TypeScript sample](/assets/imgs/react-typescript.png)

<p>Note: The &quot;Sample&quot; directory mentioned in the steps below refers to the &quot;Sample&quot; directory shown in the image.</p>

### Prerequisite:

Please ensure that Node.js is installed. The recommended version is v20.13.1.

### Steps:

<ol>
<li><p>Download the <a href="https://download2.dynamsoft.com/Samples/DWT_onlineDemo/DynamicWebTWAIN-nodejs.zip">server-side Node.js code</a>, unzip it. Under the &quot;Upload&quot; folder, there is a file &quot;server.js&quot;. This is the backend page that accepts the uploaded data. </p>
</li>
<li><p>Run the server-side project</p>
<p> Open your terminal or Command Prompt and execute the following three commands to start the project:</p>
<p> 1). Navigate to the server-side Sample directory: </p>
<pre><code>cd [path]/Upload
</code></pre>
<p> 2). Install the dependencies: </p>
<pre><code>npm install
</code></pre>
<p> 3). Run the application:</p>
<pre><code>npm start
</code></pre>
</li>
<li><p>Set the upload URL. In <code>{path}\Sample\src\environments\environment.tsx</code>, change the <code>uploadTargetURL</code> value to match the actual path of the upload server you deployed. The sample passes this URL to <a href="https://www.dynamsoft.com/web-twain/docs/info/api/WebTwain_IO.html#httpupload">HTTPUpload()</a>, which accepts both absolute and relative paths.</p>
<p> Refer to the following code snippet:</p>
</li>
</ol>
<pre><code>uploadTargetURL: 'http://localhost:2020/Upload'
</code></pre>
<ol start="4">
<li><p>Run the client-side project</p>
<p> Open your terminal or Command Prompt and execute the following three commands to start the project:</p>
<p> 1). Navigate to the Sample directory: </p>
<pre><code>cd [path]/Sample
</code></pre>
<p> 2). Install the dependencies: </p>
<pre><code>npm install
</code></pre>
<p> 3). Run the application:</p>
<pre><code>npm start
</code></pre>
</li>
<li><p>Navigate to <code>http://localhost:4200</code> in your browser to launch the sample.</p>
</li>
</ol>

<div class="multi-panel-end"></div>

<div class="multi-panel-start"></div>

This article assumes that you have downloaded and unzipped this sample: <a href="https://download2.dynamsoft.com/Samples/DWT_OnlineDemo/DynamicWebTWAIN-Vue-JavaScript.zip">DynamicWebTWAIN-Vue-JavaScript.zip</a>. After unzipping it, the directory structure is shown in the image below.

![Files and folders of the DynamicWebTWAIN-Vue-JavaScript sample](/assets/imgs/vue.png)

<p>Note: The &quot;Sample&quot; directory mentioned in the steps below refers to the &quot;Sample&quot; directory shown in the image.</p>

### Prerequisite:

Please ensure that Node.js is installed. The recommended version is v20.13.1.

### Steps:

<ol>
<li><p>Download the <a href="https://download2.dynamsoft.com/Samples/DWT_onlineDemo/DynamicWebTWAIN-nodejs.zip">server-side Node.js code</a>, unzip it. Under the &quot;Upload&quot; folder, there is a file &quot;server.js&quot;. This is the backend page that accepts the uploaded data. </p>
</li>
<li><p>Run the server-side project</p>
<p> Open your terminal or Command Prompt and execute the following three commands to start the project:</p>
<p> 1). Navigate to the server-side Sample directory: </p>
<pre><code>cd [path]/Upload
</code></pre>
<p> 2). Install the dependencies: </p>
<pre><code>npm install
</code></pre>
<p> 3). Run the application:</p>
<pre><code>npm start
</code></pre>
</li>
<li><p>Set the upload URL. In <code>{path}\Sample\src\environments\environment.js</code>, change the <code>uploadTargetURL</code> value to match the actual path of the upload server you deployed. The sample passes this URL to <a href="https://www.dynamsoft.com/web-twain/docs/info/api/WebTwain_IO.html#httpupload">HTTPUpload()</a>, which accepts both absolute and relative paths.</p>
<p> Refer to the following code snippet:</p>
</li>
</ol>
<pre><code>uploadTargetURL: 'http://localhost:2020/Upload'
</code></pre>
<ol start="4">
<li><p>Run the client-side project</p>
<p> Open your terminal or Command Prompt and execute the following three commands to start the project:</p>
<p> 1). Navigate to the Sample directory: </p>
<pre><code>cd [path]/Sample
</code></pre>
<p> 2). Install the dependencies: </p>
<pre><code>npm install
</code></pre>
<p> 3). Run the application:</p>
<pre><code>npm start
</code></pre>
</li>
<li><p>Navigate to <code>http://localhost:4200</code> in your browser to launch the sample.</p>
</li>
</ol>

<div class="multi-panel-end"></div>

<div class="multi-panel-start"></div>

This article assumes that you have downloaded and unzipped this sample: <a href="https://download2.dynamsoft.com/Samples/DWT_OnlineDemo/DynamicWebTWAIN-Vue-TypeScript.zip">DynamicWebTWAIN-Vue-TypeScript.zip</a>. After unzipping it, the directory structure is shown in the image below.

![Files and folders of the DynamicWebTWAIN-Vue-TypeScript sample](/assets/imgs/vue-typescript.png)

<p>Note: The &quot;Sample&quot; directory mentioned in the steps below refers to the &quot;Sample&quot; directory shown in the image.</p>

### Prerequisite:

Please ensure that Node.js is installed. The recommended version is v20.13.1.

### Steps:

<ol>
<li><p>Download the <a href="https://download2.dynamsoft.com/Samples/DWT_onlineDemo/DynamicWebTWAIN-nodejs.zip">server-side Node.js code</a>, unzip it. Under the &quot;Upload&quot; folder, there is a file &quot;server.js&quot;. This is the backend page that accepts the uploaded data. </p>
</li>
<li><p>Run the server-side project</p>
<p> Open your terminal or Command Prompt and execute the following three commands to start the project:</p>
<p> 1). Navigate to the server-side Sample directory: </p>
<pre><code>cd [path]/Upload
</code></pre>
<p> 2). Install the dependencies: </p>
<pre><code>npm install
</code></pre>
<p> 3). Run the application:</p>
<pre><code>npm start
</code></pre>
</li>
<li><p>Set the upload URL. In <code>{path}\Sample\src\environments\environment.ts</code>, change the <code>uploadTargetURL</code> value to match the actual path of the upload server you deployed. The sample passes this URL to <a href="https://www.dynamsoft.com/web-twain/docs/info/api/WebTwain_IO.html#httpupload">HTTPUpload()</a>, which accepts both absolute and relative paths.</p>
<p> Refer to the following code snippet:</p>
</li>
</ol>
<pre><code>uploadTargetURL: 'http://localhost:2020/Upload'
</code></pre>
<ol start="4">
<li><p>Run the client-side project</p>
<p> Open your terminal or Command Prompt and execute the following three commands to start the project:</p>
<p> 1). Navigate to the Sample directory: </p>
<pre><code>cd [path]/Sample
</code></pre>
<p> 2). Install the dependencies: </p>
<pre><code>npm install
</code></pre>
<p> 3). Run the application:</p>
<pre><code>npm start
</code></pre>
</li>
<li><p>Navigate to <code>http://localhost:4200</code> in your browser to launch the sample.</p>
</li>
</ol>

<div class="multi-panel-end"></div>

<div class="multi-panel-switching-end"></div>

### Online Demo

<p><a href="https://demo.dynamsoft.com/web-twain/">https://demo.dynamsoft.com/web-twain/</a></p>