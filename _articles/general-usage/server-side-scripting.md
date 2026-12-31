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

For the server-side upload examples below, disable script execution and direct HTTP access to `Dynamsoft_Upload` in your web server before accepting uploads. The filename checks allow a single image or PDF extension but do not verify file contents. Validate the actual format before using uploaded files.

### Upload via CSharp

#### Regular upload

``` csharp
string strImageName, strImageSize;
HttpFileCollection files = HttpContext.Current.Request.Files;
/**
 * Writes the file to the disk
 */
HttpPostedFile uploadfile = files["RemoteFile"];
strImageName = System.IO.Path.GetFileName(uploadfile.FileName);
if (strImageName != uploadfile.FileName || !System.Text.RegularExpressions.Regex.IsMatch(
    strImageName.ToLowerInvariant(), @"\A[\p{L}\p{N}_() -]+\.(bmp|jpe?g|png|tiff?|pdf)\z"))
{
    throw new ArgumentException("Invalid file name.");
}
string strImageSavePath = Server.MapPath(".") + "\\Dynamsoft_Upload\\";
if (!System.IO.Directory.Exists(strImageSavePath))
{
    System.IO.Directory.CreateDirectory(strImageSavePath);
}
String strInputFile = System.IO.Path.Combine(strImageSavePath, strImageName);
uploadfile.SaveAs(strInputFile);
/**
 * The following writes the fields to a file
 */
string path = System.IO.Path.Combine(strImageSavePath, System.IO.Path.GetFileNameWithoutExtension(strImageName) + "_1.txt");
int fieldsCount = HttpContext.Current.Request.Form.Count;
if(fieldsCount > 0){
    if (!System.IO.File.Exists(path))
    {
        using (System.IO.FileStream fs = new System.IO.FileStream(path, System.IO.FileMode.Create, System.IO.FileAccess.Write))
        {
            using (System.IO.StreamWriter sw = new System.IO.StreamWriter(fs, Encoding.UTF8))
            {
                for (int i = 0; i < fieldsCount; i++)
                {
                    // Create a file to write to.
                    sw.WriteLine(HttpContext.Current.Request.Form.Keys[i] + " :  " + HttpContext.Current.Request.Form[HttpContext.Current.Request.Form.Keys[i]] + Environment.NewLine);
                }
            }
        }
    }
}
```

#### Segmented upload

``` csharp
String filename = Request["filename"];
String range = Request.Headers["Content-Range"];
String md5 = Request.Headers["dwt-md5"];
HttpPostedFile uploadfile = HttpContext.Current.Request.Files["RemoteFile"];
if (uploadfile == null)
    throw new ArgumentException("Missing upload file.");
if (String.IsNullOrEmpty(filename))
    filename = uploadfile.FileName;
if (!System.Text.RegularExpressions.Regex.IsMatch(filename.ToLowerInvariant(),
    @"\A[\p{L}\p{N}_() -]+\.(bmp|jpe?g|png|tiff?|pdf)\z"))
    throw new ArgumentException("Invalid file name.");
string uploadDirectory = Server.MapPath("./Dynamsoft_Upload");
Directory.CreateDirectory(uploadDirectory);
string strImageName = Path.Combine(uploadDirectory, filename);
if (range != null)
{
    /**
     * The header "Content-Range" signals that it's segmented
     * The following stitches the segments together.
     */
    string[] ary = range.Replace("bytes ", "").Replace("-", "/").Split('/');
    int start, end, size;
    start = Convert.ToInt32(ary[0]);
    end = Convert.ToInt32(ary[1]);
    size = Convert.ToInt32(ary[2]);
    using (FileStream fs = new FileStream(strImageName, FileMode.OpenOrCreate, FileAccess.Write, FileShare.ReadWrite))
    {
        fs.Seek(start, SeekOrigin.Begin);
        uploadfile.InputStream.CopyTo(fs);
    }
}
else
{
    // Compatible with regular uploads
    uploadfile.SaveAs(strImageName);
}
```

#### Save to MS SQL

Create the database and table during deployment. Configure the `DwtSample` connection string in `web.config` with an application account limited to the required database operations.

For example, create the table with an auto-generated `id`, which the [download sample](#get-a-file-from-ms-sql) uses to find a file:

``` sql
CREATE TABLE uploadedimages (
    id INT IDENTITY(1,1) PRIMARY KEY,
    document_name VARCHAR(255) NOT NULL,
    document_data VARBINARY(MAX) NOT NULL
);
```

To connect with SQL Server integrated authentication:

``` xml
<connectionStrings>
    <add name="DwtSample" connectionString="Data Source=localhost;Initial Catalog=dwtsample;Integrated Security=SSPI;" providerName="System.Data.SqlClient" />
</connectionStrings>
```

Grant the application pool identity only the required `INSERT` and `SELECT` permissions on `uploadedimages`.

``` csharp
String connectionString = System.Configuration.ConfigurationManager.ConnectionStrings["DwtSample"].ConnectionString;
System.Data.SqlClient.SqlConnection Connection = new System.Data.SqlClient.SqlConnection(connectionString);
using (Connection)
{
    Connection.Open();
    /**
     * Convert the uploaded file to a byte array
     */
    int iFileLength;
    HttpFileCollection files = HttpContext.Current.Request.Files;
    HttpPostedFile uploadfile = files["RemoteFile"];
    String strImageName = uploadfile.FileName;
    iFileLength = uploadfile.ContentLength;
    Byte[] inputBuffer = new Byte[iFileLength];
    System.IO.Stream inputStream;
    inputStream = uploadfile.InputStream;
    inputStream.Read(inputBuffer, 0, iFileLength);
    inputStream.Close();
    /**
     * Save the byte array to the database
     */
    String sql_insertData = "INSERT INTO uploadedimages (document_name, document_data) VALUES (@document_name, @document_data)";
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
$fileTempName = $_FILES['RemoteFile']['tmp_name'];
$fileName = $_FILES['RemoteFile']['full_path'] ?? $_FILES['RemoteFile']['name'];
if (!preg_match('/\A[\p{L}\p{N}_() -]+\.(bmp|jpe?g|png|tiff?|pdf)\z/iu', $fileName)) {
    http_response_code(400);
    exit;
}
$uploadDirectory = __DIR__ . '/Dynamsoft_Upload/';
if ((!is_dir($uploadDirectory) && !mkdir($uploadDirectory, 0750)) ||
    !move_uploaded_file($fileTempName, $uploadDirectory . $fileName)) {
    http_response_code(500);
    exit;
}
$count = count($_POST);
if ($count > 0) {
    $_fieldsTXT = fopen($uploadDirectory . pathinfo($fileName, PATHINFO_FILENAME) . "_1.txt", "w");
    $_fields = "";
    foreach ($_POST as $key => $value) {
        $_fields = "FieldsTrue:";
        fwrite($_fieldsTXT, $key . " :  " . $value . PHP_EOL);
    }
    fclose($_fieldsTXT);
}
```

#### Save to MySQL

Create the database and table during deployment. Set `DWT_DB_HOST`, `DWT_DB_USER`, and `DWT_DB_PASSWORD` in the PHP runtime environment. Use an application account with only the required `INSERT` and `SELECT` permissions.

For example, create a filename column that can hold long client-supplied names:

``` sql
CREATE TABLE uploadedimages (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    document_name VARCHAR(255) NOT NULL,
    document_data LONGBLOB NOT NULL
);
```

``` php
// Set these environment variables for a database account with INSERT and SELECT permissions.
$servername = getenv('DWT_DB_HOST') ?: "127.0.0.1";
$username = getenv('DWT_DB_USER');
$password = getenv('DWT_DB_PASSWORD');
$password = $password === false ? '' : $password;
$dbname = "dwtsample";
if (!$username || $password === '') {
    http_response_code(500);
    exit;
}
try {
    $conn = new mysqli($servername, $username, $password, $dbname);
    $fileTempName = $_FILES['RemoteFile']['tmp_name'];	
    $fileSize = $_FILES['RemoteFile']['size'];
    $fileName = $_FILES['RemoteFile']['name'];
    $fReadHandle = fopen($fileTempName, 'rb');
    $fileContent = fread($fReadHandle, $fileSize);
    fclose($fReadHandle);
    $stmt = $conn->prepare("INSERT INTO uploadedimages (document_name, document_data) VALUES (?, ?)");
    $stmt->bind_param("ss", $fileName, $fileContent);
    $stmt->execute();
} catch (mysqli_sql_exception $error) {
    error_log($error->getMessage());
    http_response_code(500);
} finally {
    if (isset($stmt)) $stmt->close();
    if (isset($conn)) $conn->close();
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
// Create a factory for disk-based file items
DiskFileItemFactory factory = new DiskFileItemFactory();
// Configure a repository (to ensure a secure temp location is used)
ServletContext servletContext = this.getServletConfig().getServletContext();
File repository = (File) servletContext.getAttribute("javax.servlet.context.tempdir");
// Set factory constraints
factory.setRepository(repository);
// Sets the threshold beyond which files are written to disk
factory.setSizeThreshold(1024 * 1024);
// Create a new file upload handler
ServletFileUpload upload = new ServletFileUpload(factory);
// Set overall request size constraint
upload.setFileSizeMax(50L * 1024 * 1024);
upload.setSizeMax(100L * 1024 * 1024);
// Parse the request
List<FileItem> items = upload.parseRequest(request);
// Process the uploaded items
Iterator<FileItem> iter = items.iterator();
String _fields = "";
String fileName = "";
long sizeInBytes = 0;
File uploadDirectory = new File(application.getRealPath("/Dynamsoft_Upload"));
java.nio.file.Files.createDirectories(uploadDirectory.toPath());
File _fieldsTXT = File.createTempFile("fields-", ".tmp", uploadDirectory);
Writer objWriter = new BufferedWriter(new FileWriter(_fieldsTXT));
while (iter.hasNext()) {
    FileItem item = iter.next();
    // Process a regular form field
    if (item.isFormField()) {
        _fields = "FieldsTrue:";			
        String fieldName = item.getFieldName();
        String value = item.getString();			
        try {
            //File appending
            objWriter.write(fieldName + " :  " + value);
            objWriter.write(System.getProperty( "line.separator" ));
        } 
        catch (Exception e) {
            application.log("Failed to write upload form fields.", e);
            response.sendError(500);
            return;
        }			
    } 
    // Process a file upload
    else {
        if(_fields.equals("FieldsTrue:")){
            objWriter.flush();
            objWriter.close();	
        }
        else{
            objWriter.flush();
            objWriter.close();
            _fieldsTXT.delete();
        }
        String fieldName = item.getFieldName();
        fileName = item.getName();
        if (fileName == null || !fileName.matches("(?i)[\\p{L}\\p{N}_() -]+\\.(bmp|jpe?g|png|tiff?|pdf)")) {
            _fieldsTXT.delete();
            response.sendError(400, "Invalid file name.");
            return;
        }
        String contentType = item.getContentType();
        boolean isInMemory = item.isInMemory();
        sizeInBytes = item.getSize();
        if(sizeInBytes != 0){
            File uploadedFile = new File(uploadDirectory, fileName);
            if(!uploadedFile.exists())
            {
                boolean result = uploadedFile.createNewFile();
                System.out.println("File create result:"+result);
            }			
            try {
                item.write(uploadedFile);
            } 
            catch (Exception e) {
                application.log("Failed to save uploaded file.", e);
                response.sendError(500);
                return;
            }
            if(_fieldsTXT.exists())
            {
                String fieldsName = fileName.substring(0, fileName.lastIndexOf('.')) + "_1.txt";
                _fieldsTXT.renameTo(new File(uploadDirectory, fieldsName));
            }
        }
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
String strDBUser = System.getenv("DWT_DB_USER");
String strDBPassword = System.getenv("DWT_DB_PASSWORD");
if (strDBUser == null || strDBPassword == null) {
    throw new IllegalStateException("Configure DWT_DB_USER and DWT_DB_PASSWORD.");
}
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
    application.log("Failed to connect to Oracle.", e);
    response.sendError(500);
    return;
}
String fileName = "";
long sizeInBytes = 0;
// Create a factory for disk-based file items
DiskFileItemFactory factory = new DiskFileItemFactory();
// Configure a repository (to ensure a secure temp location is used)
ServletContext servletContext = this.getServletConfig().getServletContext();
File repository = (File) servletContext.getAttribute("javax.servlet.context.tempdir");
// Set factory constraints
factory.setRepository(repository);
// Sets the size threshold beyond which files are written directly to disk.
factory.setSizeThreshold(1024 * 1024);
// Create a new file upload handler
ServletFileUpload upload = new ServletFileUpload(factory);
// Set overall request size constraint
upload.setFileSizeMax(50L * 1024 * 1024);
upload.setSizeMax(100L * 1024 * 1024);
// Parse the request
List<FileItem> items = upload.parseRequest(request);
// Process the uploaded items
Iterator<FileItem> iter = items.iterator();
while (iter.hasNext()) {
    try{
        FileItem item = iter.next();				
        // Process a regular form field
        if (item.isFormField()) {} 			
        // Process a file upload
        else {
            fileName = item.getName();
            sizeInBytes = item.getSize();
            if(fileName != null && sizeInBytes != 0){
                /**
                 * Get the input stream (the file)
                 */ 
                InputStream stream_Input = item.getInputStream();
                byte[] buff = new byte[8000];
                int bytesRead = 0;
                ByteArrayOutputStream stream_BAO = new ByteArrayOutputStream();
                while((bytesRead = stream_Input.read(buff)) != -1) {
                    stream_BAO.write(buff, 0, bytesRead);
                }
                byte[] data = stream_BAO.toByteArray();
                ByteArrayInputStream stream_BAI = new ByteArrayInputStream(data);
                stream_Input.close();
                /**
                 * Save the stream into Oracle
                 */ 
                PreparedStatement preparedStatement = conn.prepareStatement("insert into dwtsample(id, document_name, document_data) values(s_tblImage.NextVal, ?, ?)");
                preparedStatement.setString(1, fileName);
                preparedStatement.setBinaryStream(2, stream_BAI, stream_BAI.available());
                preparedStatement.executeUpdate();
                preparedStatement.close();
                conn.close();
            }
        }
    }
    catch(Exception e) 
    {
        application.log("Failed to save uploaded file to Oracle.", e);
        response.sendError(500);
        return;
    }
}
```

### Upload via ColdFusion

``` html
<cfset uploadFolderPath=GetDirectoryFromPath(GetCurrentTemplatePath()) />
<cfset newFolder=uploadFolderPath & "\Dynamsoft_Upload\" />
<cffile action="upload" filefield="RemoteFile" destination="#newFolder#" nameconflict="MAKEUNIQUE" accept="image/bmp,image/jpeg,image/png,image/tiff,application/pdf" result="uploadResult" />
<cfif NOT ListFindNoCase("bmp,jpg,jpeg,png,tif,tiff,pdf", uploadResult.serverFileExt)>
    <cffile action="delete" file="#newFolder#/#uploadResult.serverFile#" />
    <cfthrow message="Unsupported file type." />
</cfif>
```

### Upload to Node Express Server

Install Express and formidable 3.x with `npm install express formidable@^3`.

``` javascript
var formidable = require('formidable');
var util = require('util');
var express = require('express');
var fs = require('fs');
var path = require('path');
var app = express();
var uploadDirectory = path.join(__dirname, 'Dynamsoft_Upload');
fs.mkdirSync(uploadDirectory, { recursive: true });
app.use(express.static(path.join(__dirname, 'public')));
app.use(function(req, res, next) {
    res.header("Access-Control-Allow-Origin", "*");
    res.header("Access-Control-Allow-Methods", "PUT, POST, GET, DELETE, OPTIONS");
    res.header("Access-Control-Allow-Headers", "*");
    next();
});
app.post('/upload', function(req, res) {
    var form = new formidable.IncomingForm();
    form.parse(req, function(err, fields, files) {
        if (err || !files.RemoteFile) return res.status(400).end();
        var file = Array.isArray(files.RemoteFile) ? files.RemoteFile[0] : files.RemoteFile;
        var fileName = file.originalFilename;
        if (!/^[\p{L}\p{N}_() -]+\.(bmp|jpe?g|png|tiff?|pdf)$/iu.test(fileName)) {
            return res.status(400).end();
        }
        fs.copyFile(file.filepath, path.join(uploadDirectory, fileName), function(err) {
            if (err) return res.status(500).end();
            res.end();
        });
    });
})
var server = app.listen(2020, function() {
    var host = server.address().address;
    var port = server.address().port;
    console.log('listening at http://%s:%s', host, port);
})
```

### Upload via MVC Controller

``` csharp
[HttpPost]
public Boolean Upload()
{
    HttpFileCollectionBase files = HttpContext.Request.Files;
    HttpPostedFileBase uploadfile = files.Get("RemoteFile");
    var uploads = Path.Combine(HostingEnvironment.ApplicationPhysicalPath, "Dynamsoft_Upload");
    if (!Directory.Exists(uploads))
    {
        Directory.CreateDirectory(uploads);
    }
    Boolean fileUploaded = false;
    for (var i = 0; i < files.Count; i++)
    {
        var file = files[i];
        if (file.ContentLength > 0)
        {
            var fileName = Path.GetFileName(file.FileName);
            if (fileName != file.FileName || !System.Text.RegularExpressions.Regex.IsMatch(
                fileName.ToLowerInvariant(), @"\A[\p{L}\p{N}_() -]+\.(bmp|jpe?g|png|tiff?|pdf)\z"))
            {
                continue;
            }
            var filePath = Path.Combine(uploads, fileName);
            file.SaveAs(filePath);
            fileUploaded = true;
        }
    }
    return fileUploaded;
}
```

### Upload to Azure

Install the `Azure.Storage.Blobs` NuGet package and create the `dwt` container. Store a Shared Key connection string with `DefaultEndpointsProtocol=https` in the protected `AzureStorage` setting in `web.config`. If you specify `BlobEndpoint`, use an HTTPS URL. Do not commit the connection string to source control.

The SDK includes the signed service version (`sv`) in the SAS URL. Return the URL over HTTPS only after verifying that the caller may write to the requested blob.

``` csharp
String resourceName = Request["imageName"];
if (String.IsNullOrEmpty(resourceName) || !System.Text.RegularExpressions.Regex.IsMatch(
    resourceName.ToLowerInvariant(), @"\A[\p{L}\p{N}_() -]+\.(bmp|jpe?g|png|tiff?|pdf)\z"))
{
    Response.StatusCode = 400;
    return;
}
String connectionString = System.Configuration.ConfigurationManager
    .ConnectionStrings["AzureStorage"].ConnectionString;
var serviceClient = new Azure.Storage.Blobs.BlobServiceClient(connectionString);
var blobClient = serviceClient.GetBlobContainerClient("dwt").GetBlobClient(resourceName);
if (blobClient.Uri.Scheme != Uri.UriSchemeHttps)
    throw new InvalidOperationException("Configure AzureStorage with an HTTPS Blob endpoint.");
var sasBuilder = new Azure.Storage.Sas.BlobSasBuilder
{
    BlobContainerName = "dwt",
    BlobName = resourceName,
    Resource = "b",
    Protocol = Azure.Storage.Sas.SasProtocol.Https,
    StartsOn = DateTimeOffset.UtcNow.AddMinutes(-5),
    ExpiresOn = DateTimeOffset.UtcNow.AddMinutes(20)
};
sasBuilder.SetPermissions(
    Azure.Storage.Sas.BlobSasPermissions.Create | Azure.Storage.Sas.BlobSasPermissions.Write);
if (!blobClient.CanGenerateSasUri)
    throw new InvalidOperationException("Configure AzureStorage with shared-key credentials to generate a SAS.");
Response.ContentType = "text/plain";
Response.Write(blobClient.GenerateSasUri(sasBuilder).AbsoluteUri);
```

### Resend the uploaded file by email

The following code uses ASP. NET (CSharp)

* Configure the server (Gmail as an example)

``` xml
<system.net>
<mailSettings>
    <smtp from="***@gmail.com">
        <network host="smtp.gmail.com" port="587" userName="***@gmail.com" password="***" enableSsl="true"/>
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
SmtpClient client = new SmtpClient();
MailAddress from = new MailAddress("***@gmail.com", " Test", System.Text.Encoding.UTF8);
MailAddress to = new MailAddress("***@gmail.com");
MailMessage message = new MailMessage(from, to);
message.Body = "This is a test email sent by ASP.NET";
message.BodyEncoding = System.Text.Encoding.UTF8;
message.Subject = "Just Testing";
message.SubjectEncoding = System.Text.Encoding.UTF8;
// Create the file attachment
Attachment data = new Attachment(uploadfile.InputStream, uploadfile.FileName);
message.Attachments.Add(data);
client.Send(message);
data.Dispose();
```

## Download a file

The following scripts download files from a server-side script as described in [downloading files over HTTP(S)](/_articles/extended-usage/file-import.md#downloading-files-over-https).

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
// `strImageID` specify the file to download
String sql_getData = "SELECT * FROM uploadedimages WHERE id = @id";
using (System.Data.SqlClient.SqlCommand sqlcmd_getData = new System.Data.SqlClient.SqlCommand(sql_getData, Connection))
{
    sqlcmd_getData.Parameters.Add("@id", System.Data.SqlDbType.Int).Value = Convert.ToInt32(strImageID);
    System.Data.SqlClient.SqlDataReader sdrRecordset = sqlcmd_getData.ExecuteReader();
    sdrRecordset.Read();
    String imgName = sdrRecordset["document_name"].ToString();
    String imgNameExtension = System.IO.Path.GetExtension(imgName).TrimStart('.').ToLowerInvariant();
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
    {
        System.Diagnostics.Trace.TraceError("Failed to write downloaded file: {0}", exc);
        throw;
    }
    Response.Flush();
    Response.Close();
}
```

### Download via PHP

#### Get a file out of MySQL

> Check out [Save to MySQL](#save-to-mysql) for code on making the connection to MySQL.

``` php
// ...Code to connect to MySQL
// `$strImageID` specify the file to download
$imageId = filter_var($strImageID, FILTER_VALIDATE_INT);
if ($imageId === false) {
    http_response_code(400);
    exit;
}
$stmt = $conn->prepare("SELECT * FROM uploadedimages WHERE id = ?");
$stmt->bind_param("i", $imageId);
$stmt->execute();
$result = $stmt->get_result();
if ($result->num_rows > 0) {
    // output data of each row
    while($row = $result->fetch_assoc()) {
        $documentName = $row["document_name"];
        $strImageExtName = strtolower(pathinfo($documentName, PATHINFO_EXTENSION));
        $documentData = $row["document_data"];
    }
}
$stmt->close();
$conn->close();
//Begin writing headers
header("Content-Description: File Transfer");
$header="Content-Disposition: attachment; filename=".$documentName.";";
header($header);
header("Content-Transfer-Encoding: binary");
// Sets the correct content type
if($strImageExtName == "bmp"){
    header('Content-Type: image/bmp');
}else if($strImageExtName == "jpg" || $strImageExtName == "jpeg"){
    header('Content-Type: image/jpeg');
}else if($strImageExtName == "tif" || $strImageExtName == "tiff"){
    header('Content-Type: image/tiff');
}else if($strImageExtName == "png"){
    header('Content-Type: image/png');
}else if($strImageExtName == "pdf"){
    header('Content-Type: application/pdf');
}
// Write the file back
echo $documentData;
```

### Download via JSP

#### Get a file out of Oracle

> Check out [Save to Oracle](#save-to-oracle) for code on making the connection to Oracle.

``` java
// ...Code to connect to Oracle
// `strImageID` specify the file to download
int imageId = Integer.parseInt(strImageID);
PreparedStatement sql_getData = conn.prepareStatement("select * from dwtsample where id = ?");
sql_getData.setInt(1, imageId);
ResultSet res_getData = sql_getData.executeQuery();

String documentName = "";
String strImageExtName = "";
String strImg="";

if (res_getData.next()){
    documentName = res_getData.getString("document_name");
    strImageExtName = documentName.substring(documentName.lastIndexOf(".") + 1);	
    Blob blob = res_getData.getBlob("document_data");
    InputStream steam_Input = blob.getBinaryStream();
    if (steam_Input != null) {
        // Gets the file as a byte array
        BufferedInputStream stream_BufferInput = new BufferedInputStream(steam_Input);
        byte[] byte_buf = new byte[(int)blob.length()];
        stream_BufferInput.read(byte_buf);
        stream_BufferInput.close();
        conn.close();

        response.setHeader("Content-disposition", "attachment; filename=\"" + documentName + "\"");
        response.setHeader("Content-Length", String.valueOf(byte_buf.length));
        // Sets the correct content type
        if(strImageExtName.equalsIgnoreCase("bmp")){
            response.setContentType("image/bmp");
        }else if(strImageExtName.equalsIgnoreCase("jpg") || strImageExtName.equalsIgnoreCase("jpeg")){
            response.setContentType("image/jpeg");
        }else if(strImageExtName.equalsIgnoreCase("tif") || strImageExtName.equalsIgnoreCase("tiff")){
            response.setContentType("image/tiff");
        }else if(strImageExtName.equalsIgnoreCase("png")){
            response.setContentType("image/png");
        }else if(strImageExtName.equalsIgnoreCase("pdf")){
            response.setContentType("application/pdf");
        }
        // Write the file back
        OutputStream stream_Output = response.getOutputStream();
        stream_Output.write(byte_buf, 0, byte_buf.length);
        stream_Output.flush();
        stream_Output.close();
    }
    else {
        out.println("<script language='javascript'>");
        out.println("alert('No image found!');");
        out.println("</script>");
    }
}
```