---
layout: default-layout
needAutoGenerateSidebar: true
title: Dynamic Web TWAIN SDK Features - Handle PDF
keywords: Dynamic Web TWAIN, Documentation, Handle PDF
breadcrumbText: Handle PDF
description: Dynamic Web TWAIN SDK Documentation Handle PDF Page
---

# Processing PDFs

In this next section, we will address all the input and output operations that allow the user to properly handle PDF files with the PDF add-on.

## Environment

* Supported on [Desktop](/_articles/introduction/system-requirements.md).

## Including the PDF add-on 

To include the PDF add-on, simply add a reference to the corresponding JavaScript file, included in the [resources folder](/_articles/faq/what-are-the-resources-files.md).

``` html
<script src="Resources/addon/dynamsoft.webtwain.addon.pdf.js"></script>
```

> If you are using the [dwt package](https://www.npmjs.com/package/dwt), the pdf add-on is already included in the main JavaScript file ( `dynamsoft.webtwain.min.js` or `dynamsoft.webtwain.min.mjs` ) which means you can skip this step.

## Input

### Open an image-only PDF file

If each PDF page contains only a full-page image, DWT can load the PDF by extracting those images. This is common for scanned documents.

### Open a PDF containing text or vector content

If the PDF contains text, vector graphics, annotations, or other complex content, use the PDF Rasterizer (`PDFR`) add-on to render the pages as images first.

> How PDFR works: As the name suggests, `PDFR` rasterizes a PDF file page by page much like a scanner. You set a resolution, and you get the resulting images in that resolution after the rasterization. 

The following code shows the basic usage

``` javascript
var onSuccess = function() {
    console.log("Loaded a file successfully!");
};
var onFailure = function(errorCode, errorString) {
    console.log(errorString);
};
DWTObject.IfShowFileDialog = true;
// PDF Addon is used here to ensure text-based PDF support
DWTObject.Addon.PDF.SetReaderOptions({
    convertMode: Dynamsoft.DWT.EnumDWT_ConvertMode.CM_RENDERALL,
    renderOptions:{
        renderAnnotations: true
    }
});
DWTObject.LoadImageEx("", Dynamsoft.DWT.EnumDWT_ImageType.IT_ALL, onSuccess, onFailure);
```

The method [`SetReaderOptions()`](/_articles/info/api/Addon_PDF.md#setreaderoptions) configures how a PDF will be rasterized when being loaded into Dynamic Web TWAIN.

#### Other methods

* [`GetReaderOptions()`](/_articles/info/api/Addon_PDF.md#getreaderoptions): This method returns the current [`ReaderOptions`](/_articles/info/api/interfaces.md#readeroptions).

## Output as PDF

### Save images as image-based PDFs

`Dynamic Web TWAIN` can output one or multiple images in the buffer as image-based PDF file(s). This feature is built into the core module, and no add-on is required as was covered in the [output](/_articles/general-usage/image-export/index.md) section.

### PDF save settings

However, some advanced features are only possible with the help of the PDF add-on. At present, that means configuring the resulting file(s) with the API [ `Write.Setup()` ](/_articles/info/api/Addon_PDF.md#writesetup) as shown below

``` javascript
DWTObject.Addon.PDF.Write.Setup({
    author: "Dynamsoft-Support-Team",
    compression: Dynamsoft.DWT.EnumDWT_PDFCompressionType.PDF_JP2000,
    pageType:Dynamsoft.DWT.EnumPDF_Page.Page_A4,
    creator: "DWT",
    creationDate: "D:20200930",
    keyWords: "TWAIN, DWT, Dynamsoft",
    modifiedDate: "D:20200930",
    producer: "Dynamsoft Corporation",
    subject: "Demoing File",
    title: "Sample PDF Made by DWT",
    version: 1.5,
    quality: 80
});
DWTObject.IfShowFileDialog = true;
DWTObject.SaveAllAsPDF("output.pdf", function() {}, function(errorCode, errorString) { console.log(errorString); });
```

From version 18.5, `Dynamic Web TWAIN` supports the generation of encrypted PDF files. For example,

``` javascript
DWTObject.Addon.PDF.Write.Setup({
    author: "Dynamsoft-Support-Team",
    compression: Dynamsoft.DWT.EnumDWT_PDFCompressionType.PDF_JP2000,
    pageType:Dynamsoft.DWT.EnumPDF_Page.Page_A4,
    creator: "DWT",
    creationDate: "D:20200930",
    keyWords: "TWAIN, DWT, Dynamsoft",
    modifiedDate: "D:20200930",
    producer: "Dynamsoft Corporation",
    subject: "Demoing File",
    title: "Sample PDF Made by DWT",
    version: 1.5,
    quality: 80,
    password: "dwtpassword"
});
DWTObject.IfShowFileDialog = true;
DWTObject.SaveAllAsPDF("output.pdf", function() {}, function(errorCode, errorString) { console.log(errorString); });
```

When you set a password prior to generating a PDF file, that password becomes necessary each time you attempt to open the file thereafter. The password does not restrict the usage permissions of the PDF. The encryption algorithm utilized is AES256, ensuring robust security measures.

## Append Pages to a PDF

If you need to append a scanned document to a PDF file and keep the rest pages unmodified. You can use the following code to read a PDF file by setting the `preserveUnmodifiedOnSave` property to `true`.

```js
DWTObject.Addon.PDF.SetReaderOptions({
  convertMode: Dynamsoft.DWT.EnumDWT_ConvertMode.CM_RENDERALL,
  preserveUnmodifiedOnSave: true, //only available for v19.0+
  renderOptions:{
    renderAnnotations: true //enable this to keep annotations
  }
});
```

Then, it will keep the unmodified pages in the PDF file instead of converting them to images when saving a new PDF file with the scanned documents.

## PDF/A

PDF/A is a version of PDF specialized for use in the archiving and long-term preservation of electronic documents. For example, it does not allow using external fonts, which will change the appearance if opening it on another device.

Starting from Web TWAIN v19.3, it can save PDF as PDF/A-1b or PDF/A-2b by specifying `pdfaVersion` in [`PDFWSettings`](/_articles/info/api/interfaces.md#pdfwsettings). PDF/A-3b support was added in v19.4.

Here is the code to do this:

```js
DWTObject.Addon.PDF.Write.Setup({
    pdfaVersion:"pdf/a-1b"
});
DWTObject.IfShowFileDialog = true;
DWTObject.SaveAllAsPDF("output.pdf", function() {}, function(errorCode, errorString) { console.log(errorString); });
```


PDF/A-1b, PDF/A-2b and PDF/A-3b are basic conformance level standards. PDF/A-1b is based on PDF version 1.4, while PDF/A-2b and PDF/A-3b are based on PDF version 1.7.

| Feature | PDF/A-1b | PDF/A-2b | PDF/A-3b |
|---------|----------|----------|----------|
| Based on PDF version | 1.4 | 1.7 | 1.7 |
| JPEG 2000 image compression | - | ✓ | ✓ |
| Transparency effects and layers | - | ✓ | ✓ |
| Embedding OpenType fonts | - | ✓ | ✓ |
| PAdES digital signatures | - | ✓ | ✓ |
| Embedding PDF/A files | - | ✓ | ✓ |
| Embedding files of any format (e.g. XML) | - | - | ✓ |

PDF/A-1b does not support JPEG 2000 image compression. Use PDF/A-2b or PDF/A-3b when the source image or PDF must use JPEG 2000. PDF/A-3b has all the features of PDF/A-2b and additionally allows embedding files of any format (such as XML data) as attachments. It is recommended to use PDF/A-2b because of the support for more features than PDF/A-1b, and use PDF/A-3b only if you need to attach non-PDF files.

Related FAQ:

* [How can I generate PDF/A files?](/_articles/faq/generate-pdf-files.md)
* [How can I load PDF/A files into the Dynamic Web TWAIN SDK?](/_articles/faq/load-pdf-files.md)

## Licensing

PDF features are license-controlled. Loading a PDF file that is not pure image requires the `PDF Rasterizer` license in addition to the core module license, because the PDF must be rasterized first. Other PDF operations, such as loading image-only PDFs or saving images as PDFs, only require the core module license.

A trial license includes all Dynamic Web TWAIN features, so you can evaluate it before purchasing. For a production license, contact [Dynamsoft Sales](https://www.dynamsoft.com/company/contact/) or your account manager.
