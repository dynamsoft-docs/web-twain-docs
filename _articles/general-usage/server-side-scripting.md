---
layout: default-layout
needAutoGenerateSidebar: true
title: Dynamic Web TWAIN SDK Development - Server Scripts
keywords: Dynamic Web TWAIN, Documentation, Development, Server Scripts
breadcrumbText: Server Scripts
description: Dynamic Web TWAIN SDK Documentation Server Scripts Page
---

# Server-side Scripting

`Dynamic Web TWAIN` is a 100% client-side library. However, it does need to interact with the server when doing operations like **Upload**, **Download**, etc. While the scripts are scattered in the documentation, we'll try to cover some important ones in this article.

## How to process uploaded files

As mentioned in our [image upload guide](/_articles/general-usage/image-export/server-upload.md), `Dynamic Web TWAIN` sends an HTTP POST request to the server when doing an upload. The file in the POST Form has the name `RemoteFile` by default. If you wish to change that, you can use [ `HttpFieldNameOfUploadedImage` ](/_articles/info/api/WebTwain_IO.md#httpfieldnameofuploadedimage). 

The following assumes the default `RemoteFile` is used and that [extra Form fields](/_articles/info/api/WebTwain_IO.md#sethttpformfield) might accompany the file.

The upload samples accept a list of file extensions only. The server makes the file name, and stores the file outside the web root or in a database. Before you use a sample, make sure that your application authenticates the caller and checks that the caller may upload or download. An extension check does not prove what a file contains, so set a size limit and treat each uploaded file as untrusted.

### Upload via CSharp

#### Regular upload

``` csharp
// Store uploads outside the web root, so that the web server cannot run or serve them
string uploadDir = @"C:\dwt-uploads";
string[] allowed = { ".bmp", ".jpg", ".jpeg", ".png", ".tif", ".tiff", ".pdf" };

HttpPostedFile uploadfile = HttpContext.Current.Request.Files["RemoteFile"];
string extension = uploadfile == null ? "" : System.IO.Path.GetExtension(uploadfile.FileName).ToLowerInvariant();
if (Array.IndexOf(allowed, extension) < 0)
{
    Response.StatusCode = 400;
    return;
}
// The server makes the name. The client name only supplies the checked extension.
string fileName = Guid.NewGuid().ToString("N") + extension;
System.IO.Directory.CreateDirectory(uploadDir);
string savePath = System.IO.Path.Combine(uploadDir, fileName);
uploadfile.SaveAs(savePath);

// Write the extra form fields to a text file next to the uploaded file
System.Collections.Specialized.NameValueCollection form = HttpContext.Current.Request.Form;
if (form.Count > 0)
{
    using (System.IO.StreamWriter sw = new System.IO.StreamWriter(savePath + ".txt", false, System.Text.Encoding.UTF8))
    {
        foreach (string key in form.AllKeys)
        {
            sw.WriteLine(key + " :  " + form[key]);
        }
    }
}
```

#### Segmented upload

``` csharp
// Needs System.IO, System.Security.Cryptography, System.Text, and System.Text.RegularExpressions
string uploadDir = @"C:\dwt-uploads"; // Outside the web root
string[] allowed = { ".bmp", ".jpg", ".jpeg", ".png", ".tif", ".tiff", ".pdf" };
const long maxSize = 100 * 1024 * 1024;

// Your application must authenticate the caller
if (!User.Identity.IsAuthenticated)
{
    Response.StatusCode = 401;
    return;
}
HttpPostedFile uploadfile = Request.Files["RemoteFile"];
string extension = uploadfile == null ? "" : Path.GetExtension(uploadfile.FileName).ToLowerInvariant();
if (Array.IndexOf(allowed, extension) < 0)
{
    Response.StatusCode = 400;
    return;
}

// The header "Content-Range" signals that the upload is segmented
long start = 0;
string range = Request.Headers["Content-Range"];
if (range != null)
{
    Match match = Regex.Match(range, @"^bytes (\d{1,12})-\d{1,12}/\d{1,12}$");
    if (!match.Success)
    {
        Response.StatusCode = 400;
        return;
    }
    start = long.Parse(match.Groups[1].Value);
}
if (start + uploadfile.ContentLength > maxSize)
{
    Response.StatusCode = 400;
    return;
}

// All segments of a file must reach the same name.
// The server derives it from the caller and the file name, so a new upload with the same name replaces the old one.
byte[] hash;
using (SHA256 sha = SHA256.Create())
{
    hash = sha.ComputeHash(Encoding.UTF8.GetBytes(User.Identity.Name + "\n" + uploadfile.FileName));
}
string path = Path.Combine(uploadDir, BitConverter.ToString(hash).Replace("-", "") + extension);

// Stitch the segments together
Directory.CreateDirectory(uploadDir);
using (FileStream fs = new FileStream(path, start == 0 ? FileMode.Create : FileMode.OpenOrCreate, FileAccess.Write))
{
    fs.Seek(start, SeekOrigin.Begin);
    uploadfile.InputStream.CopyTo(fs);
}
```

#### Save to MS SQL

``` csharp
//Connect to SQL
String serverName = "YOUR-SERVER-NAME";
String userName = "test";
String password = "Aa000000";
String dbName = "dwtsample";
String tableName = "uploadedimages";
System.Data.SqlClient.SqlConnection tmpConn = new System.Data.SqlClient.SqlConnection("Data Source = " + serverName + ";User ID = " + userName + ";Pwd = " + password + ";");
String sqlCreateDBQuery = "SELECT database_id FROM sys.databases WHERE Name = @db_name";
using (tmpConn)
{
    using (System.Data.SqlClient.SqlCommand sqlCmd = new System.Data.SqlClient.SqlCommand(sqlCreateDBQuery, tmpConn))
    {
        sqlCmd.Parameters.Add("@db_name", System.Data.SqlDbType.NVarChar, 128).Value = dbName;
        tmpConn.Open();
        object resultObj = sqlCmd.ExecuteScalar();
        int databaseID = 0;
        if (resultObj != null)
        {
            int.TryParse(resultObj.ToString(), out databaseID);
        }
        // Database doesn't exist, create one
        // Parameters cannot stand for database or table names. Never build these names from user input.
        if (databaseID == 0)
        {
            String sql_newdb = "CREATE DATABASE " + dbName;
            using (System.Data.SqlClient.SqlCommand sqlcmd_newdb = new System.Data.SqlClient.SqlCommand(sql_newdb, tmpConn))
            {
                sqlcmd_newdb.ExecuteScalar();
            }
        }
    }
    tmpConn.Close();
}
System.Data.SqlClient.SqlConnection Connection = new System.Data.SqlClient.SqlConnection("Data Source = " + serverName + ";User ID = " + userName + ";Pwd = " + password + ";Initial Catalog =" + dbName + ";");
using (Connection)
{
    Connection.Open();
    String sql_checkTable = @"IF EXISTS(SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME=@table_name) SELECT 1 ELSE SELECT 0";
    using (System.Data.SqlClient.SqlCommand sqlcmd_checkTable = new System.Data.SqlClient.SqlCommand(sql_checkTable, Connection))
    {
        sqlcmd_checkTable.Parameters.Add("@table_name", System.Data.SqlDbType.NVarChar, 128).Value = tableName;
        object result_obj = sqlcmd_checkTable.ExecuteScalar();
        int table_exists = 0;
        if (result_obj != null)
        {
            int.TryParse(result_obj.ToString(), out table_exists);
        }
        // Table doesn't exist, create one
        if (table_exists == 0)
        {
            String sql_newTable = @"CREATE TABLE " + tableName + " (id int NOT NULL IDENTITY (1, 1), document_name varchar(255) NOT NULL, document_data image NOT NULL) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]";
            using (System.Data.SqlClient.SqlCommand sqlcmd_newTable = new System.Data.SqlClient.SqlCommand(sql_newTable, Connection))
            {
                sqlcmd_newTable.ExecuteScalar();
            }
        }
    }
    /**
     * Convert the uploaded file to a byte array
     */
    int iFileLength;
    HttpFileCollection files = HttpContext.Current.Request.Files;
    HttpPostedFile uploadfile = files["RemoteFile"];
    string[] allowed = { ".bmp", ".jpg", ".jpeg", ".png", ".tif", ".tiff", ".pdf" };
    String extension = uploadfile == null ? "" : System.IO.Path.GetExtension(uploadfile.FileName).ToLowerInvariant();
    if (Array.IndexOf(allowed, extension) < 0)
    {
        Response.StatusCode = 400;
        return;
    }
    // The server makes the name
    String strImageName = Guid.NewGuid().ToString("N") + extension;
    iFileLength = uploadfile.ContentLength;
    Byte[] inputBuffer = new Byte[iFileLength];
    System.IO.Stream inputStream;
    inputStream = uploadfile.InputStream;
    inputStream.Read(inputBuffer, 0, iFileLength);
    inputStream.Close();
    /**
     * Save the byte array to the database
     */
    String sql_insertData = "INSERT INTO " + tableName + " (document_name, document_data) VALUES (@document_name, @document_data)";
    using (System.Data.SqlClient.SqlCommand sqlcmd_insertData = new System.Data.SqlClient.SqlCommand(sql_insertData, Connection))
    {
        sqlcmd_insertData.Parameters.Add("@document_data", System.Data.SqlDbType.Binary, iFileLength).Value = inputBuffer;
        sqlcmd_insertData.Parameters.Add("@document_name", System.Data.SqlDbType.VarChar, 255).Value = strImageName;
        sqlcmd_insertData.ExecuteScalar();
    }
    Connection.Close();
}
```

### Upload via PHP

#### Upload and save to the disk

``` php
// Store uploads outside the web root, so that the web server cannot run or serve them
$uploadDir = "/var/dwt-uploads";
$allowed = ["bmp", "jpg", "jpeg", "png", "tif", "tiff", "pdf"];

$file = $_FILES['RemoteFile'] ?? null;
$extension = $file ? strtolower(pathinfo($file['name'], PATHINFO_EXTENSION)) : "";
if (!$file || $file['error'] !== UPLOAD_ERR_OK || !in_array($extension, $allowed, true)) {
    http_response_code(400);
    exit;
}
// The server makes the name. The client name only supplies the checked extension.
$filePath = $uploadDir . "/" . bin2hex(random_bytes(16)) . "." . $extension;
if (!is_dir($uploadDir)) {
    mkdir($uploadDir, 0700, true);
}
if (!move_uploaded_file($file['tmp_name'], $filePath)) {
    http_response_code(500);
    exit;
}
// Write the extra form fields to a text file next to the uploaded file
if (count($_POST) > 0) {
    $fields = "";
    foreach ($_POST as $key => $value) {
        $fields .= $key . " :  " . print_r($value, true) . PHP_EOL;
    }
    file_put_contents($filePath . ".txt", $fields);
}
```

#### Save to MySQL

``` php
// Interacting with MySQL
$servername = "127.0.0.1";
$username = "root";
$password = "awesome";
$dbname = "dwtsample";
$tablename = "uploadedimages";
// Create connection
$conn = new mysqli($servername, $username, $password);
// Check connection
if ($conn->connect_error) {
    // Log the details. Do not send them to the client.
    error_log("Connection failed: " . $conn->connect_error);
    http_response_code(500);
    exit;
} else {
    // Create the database if it does not exist
    // Placeholders cannot stand for database or table names. Never build these names from user input.
    if ($conn->query("CREATE DATABASE IF NOT EXISTS ".$dbname) !== TRUE) {
        error_log("Error creating database: " . $conn->error);
        http_response_code(500);
        exit;
    }
    mysqli_select_db($conn, $dbname);
    // Check Table Existence
    $sql_showtable = "SHOW TABLES LIKE '".$tablename."'";
    $rowcount = mysqli_num_rows($conn->query($sql_showtable));
    if ($rowcount > 0) {
        // echo "the table exists";
    } else {
        // sql to create table
        $sql_newtable = "CREATE TABLE ".$tablename." (
        id INT(6) UNSIGNED AUTO_INCREMENT PRIMARY KEY, 
        document_name VARCHAR(255) NOT NULL,
        document_data longblob NOT NULL,
        reg_date TIMESTAMP
        )";
        if ($conn->query($sql_newtable) === TRUE) {
        // echo "Table ".$tablename." created successfully";
        } else {
            error_log("Error creating table: " . $conn->error);
            http_response_code(500);
            exit;
        }
    }
    $allowed = ["bmp", "jpg", "jpeg", "png", "tif", "tiff", "pdf"];
    $file = $_FILES['RemoteFile'] ?? null;
    $extension = $file ? strtolower(pathinfo($file['name'], PATHINFO_EXTENSION)) : "";
    if (!$file || $file['error'] !== UPLOAD_ERR_OK || !in_array($extension, $allowed, true)) {
        http_response_code(400);
        exit;
    }
    // The server makes the name
    $fileName = bin2hex(random_bytes(16)) . "." . $extension;
    $fileContent = file_get_contents($file['tmp_name']);
    // A prepared statement keeps the file name and the file content out of the SQL text
    $stmt = $conn->prepare("INSERT INTO ".$tablename." (document_name,document_data) VALUES (?, ?)");
    $stmt->bind_param("ss", $fileName, $fileContent);
    if ($stmt->execute()) {
        // echo "File saved in db successfully.";
    } else {
        error_log("Error saving file: " . $stmt->error);
        http_response_code(500);
        exit;
    }
    $conn->close();
}
```

### Upload via JSP

#### Use JSP packages to save the uploaded file

The following packages are required

``` jsp
<%@  page language="java" import="java.io.*,java.util.*,org.apache.commons.fileupload.*,org.apache.commons.fileupload.disk.*,org.apache.commons.fileupload.servlet.*"%>
```

The code to save the file to the disk

``` java
// Store uploads outside the web root, so that the server cannot run or serve them
File uploadDir = new File("/var/dwt-uploads");
List<String> allowed = Arrays.asList("bmp", "jpg", "jpeg", "png", "tif", "tiff", "pdf");

// Create a factory for disk-based file items
DiskFileItemFactory factory = new DiskFileItemFactory();
// Configure a repository (to ensure a secure temp location is used)
ServletContext servletContext = this.getServletConfig().getServletContext();
File repository = (File) servletContext.getAttribute("javax.servlet.context.tempdir");
factory.setRepository(repository);
// Create a new file upload handler
ServletFileUpload upload = new ServletFileUpload(factory);
// Limit the size of the request
upload.setSizeMax(100 * 1024 * 1024);
// Parse the request
List<FileItem> items = upload.parseRequest(request);

StringBuilder fields = new StringBuilder();
FileItem fileItem = null;
for (FileItem item : items) {
    if (item.isFormField()) {
        fields.append(item.getFieldName() + " :  " + item.getString() + System.getProperty("line.separator"));
    } else if ("RemoteFile".equals(item.getFieldName())) {
        fileItem = item;
    }
}
String clientName = fileItem == null || fileItem.getName() == null ? "" : fileItem.getName();
String extension = clientName.substring(clientName.lastIndexOf('.') + 1).toLowerCase(Locale.ROOT);
if (!allowed.contains(extension)) {
    response.sendError(HttpServletResponse.SC_BAD_REQUEST);
    return;
}
// The server makes the name. The client name only supplies the checked extension.
File target = new File(uploadDir, UUID.randomUUID() + "." + extension);
uploadDir.mkdirs();
fileItem.write(target);
// Write the form fields to a text file next to the uploaded file
if (fields.length() > 0) {
    try (Writer writer = new OutputStreamWriter(new FileOutputStream(target + ".txt"), "UTF-8")) {
        writer.write(fields.toString());
    }
}
```

#### Save to Oracle

The following packages are required

``` jsp
<%@  page language="java" import="java.sql.*,java.io.*,java.util.*,org.apache.commons.fileupload.*,org.apache.commons.fileupload.disk.*,org.apache.commons.fileupload.servlet.*"%>
```

The code to save the file to Oracle

``` java
// Prepare credentials for connecting to Oracle, here we use Oracle express (XE)
String strDBUser = "dwtDB"; //database,schema name as well
String strDBPassword = "NotRealPWD";
String strDriverName = "oracle.jdbc.driver.OracleDriver";
String strConnString = "jdbc:oracle:thin:@127.0.0.1:1521:XE";
Connection conn=null;
// Test Database Connection
try
{
    Class.forName(strDriverName).newInstance();
    conn = DriverManager.getConnection(strConnString, strDBUser, strDBPassword);
    conn.setAutoCommit(true);
}
catch(Exception e)
{
    // Log the details. Do not send them to the client.
    application.log("Database connection failed", e);
    response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
    return;
}
List<String> allowed = Arrays.asList("bmp", "jpg", "jpeg", "png", "tif", "tiff", "pdf");
// Create a factory for disk-based file items
DiskFileItemFactory factory = new DiskFileItemFactory();
// Configure a repository (to ensure a secure temp location is used)
ServletContext servletContext = this.getServletConfig().getServletContext();
File repository = (File) servletContext.getAttribute("javax.servlet.context.tempdir");
factory.setRepository(repository);
// Create a new file upload handler
ServletFileUpload upload = new ServletFileUpload(factory);
// Limit the size of the request
upload.setSizeMax(100 * 1024 * 1024);
// Parse the request
List<FileItem> items = upload.parseRequest(request);
// Process the uploaded files
for (FileItem item : items) {
    if (item.isFormField() || !"RemoteFile".equals(item.getFieldName())) {
        continue;
    }
    String clientName = item.getName() == null ? "" : item.getName();
    String extension = clientName.substring(clientName.lastIndexOf('.') + 1).toLowerCase(Locale.ROOT);
    if (!allowed.contains(extension)) {
        response.sendError(HttpServletResponse.SC_BAD_REQUEST);
        break;
    }
    // Save the file into Oracle under a name that the server makes
    try (InputStream input = item.getInputStream();
         PreparedStatement statement = conn.prepareStatement("insert into dwtsample(id, document_name, document_data) values(s_tblImage.NextVal, ?, ?)")) {
        statement.setString(1, UUID.randomUUID() + "." + extension);
        statement.setBinaryStream(2, input, (int) item.getSize());
        statement.executeUpdate();
    }
    catch (Exception e) {
        application.log("Upload failed", e);
        response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        break;
    }
}
conn.close();
```

### Upload via ColdFusion

``` html
<!--- Outside the web root --->
<cfset uploadDir="C:\dwt-uploads\" />
<!--- Receive the file in the temporary directory, and check it there --->
<cffile action="upload" filefield="RemoteFile" destination="#GetTempDirectory()#" nameconflict="MakeUnique" />
<cfset tempFile=cffile.serverDirectory & "/" & cffile.serverFile />
<cfset extension=LCase(cffile.serverFileExt) />
<cfif NOT ListFind("bmp,jpg,jpeg,png,tif,tiff,pdf", extension)>
    <cffile action="delete" file="#tempFile#" />
    <cfheader statuscode="400" />
    <cfabort />
</cfif>
<!--- The server makes the name --->
<cffile action="move" source="#tempFile#" destination="#uploadDir##CreateUUID()#.#extension#" />
```

### Upload to Node Express Server

``` javascript
const express = require('express');
const formidable = require('formidable');
const crypto = require('crypto');
const fs = require('fs');
const path = require('path');

// A directory that no web server serves
const uploadDir = '/var/dwt-uploads';
const allowed = ['.bmp', '.jpg', '.jpeg', '.png', '.tif', '.tiff', '.pdf'];
// The origin of the page that uploads, if it differs from the origin of this server
const allowedOrigin = 'https://app.example.com';
fs.mkdirSync(uploadDir, { recursive: true });

const app = express();
app.use(function(req, res, next) {
    res.header('Access-Control-Allow-Origin', allowedOrigin);
    res.header('Access-Control-Allow-Headers', '*');
    next();
});
// Add your authentication middleware before this route
app.post('/upload', function(req, res) {
    const form = new formidable.IncomingForm({ uploadDir: uploadDir, maxFileSize: 100 * 1024 * 1024 });
    form.parse(req, function(err, fields, files) {
        if (err || !files.RemoteFile) {
            res.status(400).end();
            return;
        }
        const file = files.RemoteFile[0];
        const extension = path.extname(file.originalFilename || '').toLowerCase();
        if (!allowed.includes(extension)) {
            fs.rm(file.filepath, function() { res.status(400).end(); });
            return;
        }
        // The server makes the name. The client name only supplies the checked extension.
        fs.rename(file.filepath, path.join(uploadDir, crypto.randomUUID() + extension), function(err) {
            res.status(err ? 500 : 200).end();
        });
    });
});
app.listen(2020);
```

### Upload via MVC Controller

``` csharp
[Authorize]
[HttpPost]
public Boolean Upload()
{
    string[] allowed = { ".bmp", ".jpg", ".jpeg", ".png", ".tif", ".tiff", ".pdf" };
    HttpFileCollectionBase files = HttpContext.Request.Files;
    var uploads = @"C:\dwt-uploads"; // Outside the web root
    Directory.CreateDirectory(uploads);
    Boolean fileUploaded = false;
    for (var i = 0; i < files.Count; i++)
    {
        var file = files[i];
        var extension = Path.GetExtension(file.FileName).ToLowerInvariant();
        if (file.ContentLength > 0 && Array.IndexOf(allowed, extension) >= 0)
        {
            // The server makes the name
            file.SaveAs(Path.Combine(uploads, Guid.NewGuid().ToString("N") + extension));
            fileUploaded = true;
        }
    }
    return fileUploaded;
}
```

### Upload to Azure

The server returns a shared access signature (SAS) URL with which the client can write one blob. It uses the [`Azure.Storage.Blobs`](https://www.nuget.org/packages/Azure.Storage.Blobs) package.

``` csharp
// Needs Azure.Storage, Azure.Storage.Sas, and System.IO
// Your application must authenticate the caller
if (!User.Identity.IsAuthenticated)
{
    Response.StatusCode = 401;
    return;
}
string[] allowed = { ".bmp", ".jpg", ".jpeg", ".png", ".tif", ".tiff", ".pdf" };
string extension = Path.GetExtension(Request["imageName"] ?? "").ToLowerInvariant();
if (Array.IndexOf(allowed, extension) < 0)
{
    Response.StatusCode = 400;
    return;
}
string accountName = "YOUR-ACCOUNT-NAME";
string containerName = "dwt";
// Keep the account key out of the source code
var credential = new StorageSharedKeyCredential(accountName, Environment.GetEnvironmentVariable("AZURE_STORAGE_KEY"));
// The server makes the blob name
string blobName = Guid.NewGuid().ToString("N") + extension;
var sas = new BlobSasBuilder
{
    BlobContainerName = containerName,
    BlobName = blobName,
    Resource = "b", // One blob, not the whole container
    ExpiresOn = DateTimeOffset.UtcNow.AddMinutes(5)
};
sas.SetPermissions(BlobSasPermissions.Create | BlobSasPermissions.Write);
Response.ContentType = "text/plain";
Response.Write($"https://{accountName}.blob.core.windows.net/{containerName}/{blobName}?{sas.ToSasQueryParameters(credential)}");
```

### Resend the uploaded file by email

The following code uses ASP.NET (CSharp)

* Configure the server (Gmail as an example)

``` xml
<system.net>
<mailSettings>
    <smtp from="***@gmail.com">
        <network host="smtp.gmail.com" port="25" userName="***@gmail.com" password="***" enableSsl="true"/>
    </smtp>
</mailSettings>
</system.net>
```

* Make use of the `System.Net.Mail` namespace 

``` csharp
using System.Net.Mail;
```

* Add code to email the file as an attachment

``` csharp
HttpFileCollection files = HttpContext.Current.Request.Files;
HttpPostedFile uploadfile = files["RemoteFile"];
string[] allowed = { ".bmp", ".jpg", ".jpeg", ".png", ".tif", ".tiff", ".pdf" };
string extension = uploadfile == null ? "" : System.IO.Path.GetExtension(uploadfile.FileName).ToLowerInvariant();
if (Array.IndexOf(allowed, extension) < 0)
{
    Response.StatusCode = 400;
    return;
}
SmtpClient client = new SmtpClient();
MailAddress from = new MailAddress("***@gmail.com", " Test", System.Text.Encoding.UTF8);
MailAddress to = new MailAddress("***@gmail.com");
MailMessage message = new MailMessage(from, to);
message.Body = "This is a test email sent by ASP.NET";
message.BodyEncoding = System.Text.Encoding.UTF8;
message.Subject = "Just Testing";
message.SubjectEncoding = System.Text.Encoding.UTF8;
// Create the file attachment
Attachment data = new Attachment(uploadfile.InputStream, "scan" + extension);
message.Attachments.Add(data);
client.Send(message);
data.Dispose();
```

## Download a file

The following scripts are used for [downloading from a URL which points to a server-side script](/_articles/extended-usage/file-import.md#downloading-files-over-https)

### Download via CSharp

#### Get a file on the disk

``` csharp
String fileName = "sample.tif";
String filePath = Server.MapPath(".") + "\\files\\" + fileName;
System.IO.FileInfo fileInfo = new System.IO.FileInfo(filePath);
Response.ClearContent();
Response.ClearHeaders();
Response.Clear();
Response.Buffer = true;
String fileNameEncode;
fileNameEncode = HttpUtility.UrlEncode(fileName, System.Text.Encoding.UTF8);
fileNameEncode = fileNameEncode.Replace("+", "%20");
String appendedheader = "attachment;filename=" + fileNameEncode;
Response.AppendHeader("Content-Disposition", appendedheader);
Response.WriteFile(fileInfo.FullName);
```

#### Get a file from MS SQL

> Check out [Save to MS SQL](#save-to-ms-sql) for code on making the connection to the SQL.

``` csharp
// ...Code to connect to MS SQL
// `strImageID` specifies the file to download
// Before you return the file, check that the caller may read it.
// Pass it as a parameter. Never concatenate request values into SQL.
String sql_getData = "SELECT * FROM " + tableName + " WHERE id = @id";
using (System.Data.SqlClient.SqlCommand sqlcmd_getData = new System.Data.SqlClient.SqlCommand(sql_getData, Connection))
{
    sqlcmd_getData.Parameters.Add("@id", System.Data.SqlDbType.Int).Value = Convert.ToInt32(strImageID);
    System.Data.SqlClient.SqlDataReader sdrRecordset = sqlcmd_getData.ExecuteReader();
    if (!sdrRecordset.Read())
    {
        Response.StatusCode = 404;
        return;
    }
    String imgName = sdrRecordset["document_name"].ToString();
    String imgNameExtension = imgName.Substring(imgName.LastIndexOf(".") + 1);
    // Reads the file data as byte array
    byte[] byFileData = (byte[])sdrRecordset["document_data"];
    sdrRecordset.Close();
    Connection.Close();
    sdrRecordset = null;
    Response.Clear();
    Response.Buffer = true;
    switch(imgNameExtension)
    {
        // Sets the correct content type
        case "bmp": Response.ContentType = "image/bmp"; break;
        case "jpg":
        case "jpeg": Response.ContentType = "image/jpeg"; break;
        case "tif":
        case "tiff": Response.ContentType = "image/tiff"; break;
        case "png": Response.ContentType = "image/png"; break;
        case "pdf": Response.ContentType = "application/pdf"; break;
        default: break;
    }
    try
    {
        // Write the file back
        String fileNameEncode;
        fileNameEncode = HttpUtility.UrlEncode(imgName, System.Text.Encoding.UTF8);
        fileNameEncode = fileNameEncode.Replace("+", "%20");
        String appendedheader = "attachment;filename=" + fileNameEncode;
        Response.AppendHeader("Content-Disposition", appendedheader);
        Response.OutputStream.Write(byFileData, 0, byFileData.Length);
    }
    catch (Exception exc)
    {}
    Response.Flush();
    Response.Close();
}
```

### Download via PHP

#### Get a file out of MySQL

> Check out [Save to MySQL](#save-to-mysql) for code on making the connection to MySQL.

``` php
// ...Code to connect to MySQL
// `$strImageID` specifies the file to download
// Before you return the file, check that the caller may read it.
$stmt = $conn->prepare("SELECT document_name, document_data FROM ".$tablename." WHERE id = ?");
$stmt->bind_param("i", $strImageID);
$stmt->execute();
$row = $stmt->get_result()->fetch_assoc();
$conn->close();
if (!$row) {
    http_response_code(404);
    exit;
}
// Sets the correct content type
$types = [
    "bmp" => "image/bmp", "jpg" => "image/jpeg", "jpeg" => "image/jpeg", "png" => "image/png",
    "tif" => "image/tiff", "tiff" => "image/tiff", "pdf" => "application/pdf"
];
$extension = strtolower(pathinfo($row["document_name"], PATHINFO_EXTENSION));
header("Content-Type: " . ($types[$extension] ?? "application/octet-stream"));
header("X-Content-Type-Options: nosniff");
// Encode the name, so that it cannot change the header
header("Content-Disposition: attachment; filename*=UTF-8''" . rawurlencode($row["document_name"]));
// Write the file back
echo $row["document_data"];
```

### Download via JSP

#### Get a file out of Oracle

> Check out [Save to Oracle](#save-to-oracle) for code on making the connection to Oracle.

``` java
// ...Code to connect to Oracle
// Needs java.sql.*, java.io.*, java.net.URLEncoder, and java.util.Locale
// `strImageID` specifies the file to download
// Before you return the file, check that the caller may read it.
PreparedStatement sql_getData = conn.prepareStatement("select document_name, document_data from dwtsample where id = ?");
sql_getData.setInt(1, Integer.parseInt(strImageID));
ResultSet res_getData = sql_getData.executeQuery();

if (!res_getData.next()) {
    conn.close();
    response.sendError(HttpServletResponse.SC_NOT_FOUND);
    return;
}
String documentName = res_getData.getString("document_name");
Blob blob = res_getData.getBlob("document_data");
byte[] data = blob.getBytes(1, (int) blob.length());
conn.close();

// Sets the correct content type
String extension = documentName.substring(documentName.lastIndexOf('.') + 1).toLowerCase(Locale.ROOT);
if ("bmp".equals(extension) || "png".equals(extension)) {
    response.setContentType("image/" + extension);
} else if ("jpg".equals(extension) || "jpeg".equals(extension)) {
    response.setContentType("image/jpeg");
} else if ("tif".equals(extension) || "tiff".equals(extension)) {
    response.setContentType("image/tiff");
} else if ("pdf".equals(extension)) {
    response.setContentType("application/pdf");
} else {
    response.setContentType("application/octet-stream");
}
response.setHeader("X-Content-Type-Options", "nosniff");
// Encode the name, so that it cannot change the header
response.setHeader("Content-Disposition", "attachment; filename*=UTF-8''" + URLEncoder.encode(documentName, "UTF-8").replace("+", "%20"));
response.setContentLength(data.length);
// Write the file back
OutputStream stream_Output = response.getOutputStream();
stream_Output.write(data);
stream_Output.flush();
```