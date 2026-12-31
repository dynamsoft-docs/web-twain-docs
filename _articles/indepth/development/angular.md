---
layout: default-layout
needAutoGenerateSidebar: true
title: Dynamic Web TWAIN SDK Development - Angular Integration
keywords: Dynamic Web TWAIN, Documentation, Development, Angular Integration
breadcrumbText: Angular Integration
description: Dynamic Web TWAIN SDK Documentation Angular Integration Page
---

# Use Web TWAIN in Angular

[Angular](https://angular.io/) is one of the most popular and mature JavaScript frameworks. Check out the following on how to implement `Dynamic Web TWAIN` into an Angular application.

![](https://www.dynamsoft.com/web-twain/docs/assets/imgs/download.png) [Sample of dwt-angular-advanced](https://github.com/dynamsoft-dwt/dwt-angular-advanced)

## Preparation

### Environment

- [Node.js](https://nodejs.org/) v24.24.0
- [Angular CLI](https://angular.dev/tools/cli) 22.3.2
- Dynamic Web TWAIN 19.5.2

### Dynamic Web TWAIN prerequisites

- Obtain a valid trial or full license key. Replace `YOUR-PRODUCT-KEY` in `src/app/dwt/dwt.ts` with your key before running the project.
- To scan from a local scanner, [install the Dynamic Web TWAIN Service](/_articles/extended-usage/dynamsoft-service-configuration.md#installation-of-dynamic-web-twain-service) on the computer running the browser.

## Create the sample project

### Create an out-of-the-box raw Angular application

``` cmd
npx @angular/cli@22.3.2 new dwt-angular --defaults
```

> This example uses client-side rendering. If prompted, choose **No** for server-side rendering (SSR) and prerendering (SSG). In an existing SSR application, import and initialize DWT only in the browser because it requires browser APIs.

### **cd** to the root directory of the application and install the dependencies

``` cmd
cd dwt-angular
npm install --save-dev --save-exact @angular/cli@22.3.2
npm install --save-exact dwt@19.5.2
```

## Configure the project

Open `angular.json` and add the following lines to `"build"/"options"/"assets"` .

> These lines will copy the static files necessary to run `Dynamic Web TWAIN` to the resulting project.

``` json
{
    "glob": "**/*",
    "input": "./node_modules/dwt/dist",
    "output": "assets/dwt-resources"
}
```

We can get these resource files in a few different ways. See our [resource loading guide](/_articles/general-usage/resource-loading.md) to see how to load resource files from our official SDK, CDNs, or package managers.

For production builds, the initial bundle with DWT exceeds Angular's default 1 MB limit. In `angular.json`, update only the `initial` entry in `build.configurations.production.budgets` for this example:

``` json
{
  "type": "initial",
  "maximumWarning": "1.5mb",
  "maximumError": "2mb"
}
```

## Start to implement

### Generate a component

``` cmd
npx ng generate component dwt
```

### Edit the component

* Replace the contents of `src/app/dwt/dwt.html` with a button and a container for the viewer.

``` html
<button (click)="acquireImage()">Acquire Images</button>
<div id="dwtcontrolContainer" style="width: 300px; height: 400px;"></div>
```

* In `src/app/dwt/dwt.ts`, import `Dynamsoft` and the `WebTwain` type. Disable automatic loading so the component controls when the viewer is created.

``` typescript
import Dynamsoft from 'dwt';
import type { WebTwain } from 'dwt/dist/types/WebTwain';

Dynamsoft.DWT.AutoLoad = false;
Dynamsoft.DWT.ProductKey = 'YOUR-PRODUCT-KEY';
Dynamsoft.DWT.ResourcesPath = 'assets/dwt-resources';
```

* Set `ResourcesPath` to the location specified in [Configure the project](#configure-the-project).
* In the `Dwt` class, implement `AfterViewInit` and `OnDestroy` as shown in [Review the Complete Code](#review-the-complete-code). Call `CreateDWTObject` in `ngAfterViewInit()` once the viewer container exists. Store the instance in the success callback.
* In `acquireImage()`, check that the instance is ready before selecting a scanner and still active before starting the scan.
* In `ngOnDestroy()`, clear the reference and call `DeleteDWTObject` for this container. Ignore callbacks that arrive after the component is destroyed.

* Replace the contents of `src/app/app.html` with the following:

``` html
<app-dwt></app-dwt>
```

* In `src/app/app.ts`, replace the `RouterOutlet` import with the `Dwt` import and update the `imports` array in `@Component`:

``` typescript
import { Dwt } from './dwt/dwt';
```

``` typescript
imports: [Dwt],
```

### Review the Complete Code

* `src/app/dwt/dwt.html`

``` html
<button (click)="acquireImage()">Acquire Images</button>
<div id="dwtcontrolContainer" style="width: 300px; height: 400px;"></div>
```

* `src/app/dwt/dwt.ts`

``` typescript
import { AfterViewInit, Component, OnDestroy } from '@angular/core';
import Dynamsoft from 'dwt';
import type { WebTwain } from 'dwt/dist/types/WebTwain';

Dynamsoft.DWT.AutoLoad = false;
Dynamsoft.DWT.ProductKey = 'YOUR-PRODUCT-KEY';
Dynamsoft.DWT.ResourcesPath = 'assets/dwt-resources';

@Component({
  selector: 'app-dwt',
  imports: [],
  templateUrl: './dwt.html',
  styleUrl: './dwt.css'
})
export class Dwt implements AfterViewInit, OnDestroy {
  private readonly containerId = 'dwtcontrolContainer';
  private DWTObject: WebTwain | null = null;
  private destroyed = false;

  ngAfterViewInit(): void {
    Dynamsoft.DWT.CreateDWTObject(
      this.containerId,
      (instance) => {
        if (!this.destroyed) this.DWTObject = instance;
      },
      (error) => {
        if (!this.destroyed) console.error(error.message);
      }
    );
  }

  async acquireImage(): Promise<void> {
    const instance = this.DWTObject;
    if (!instance) return;

    try {
      await instance.SelectSourceAsync();
      if (this.DWTObject !== instance) return;
      await instance.AcquireImageAsync({ IfCloseSourceAfterAcquire: true });
    } catch (error) {
      console.error(error);
    }
  }

  ngOnDestroy(): void {
    this.destroyed = true;
    this.DWTObject = null;
    Dynamsoft.DWT.DeleteDWTObject(this.containerId);
  }
}
```
> Note:
> * `ProductKey` must be set to a valid trial or full key.

* `src/app/app.html`

``` html
<app-dwt></app-dwt>
```

* `src/app/app.ts`

``` typescript
import { Component, signal } from '@angular/core';
import { Dwt } from './dwt/dwt';

@Component({
  selector: 'app-root',
  imports: [Dwt],
  templateUrl: './app.html',
  styleUrl: './app.css'
})
export class App {
  protected readonly title = signal('dwt-angular');
}
```

## Try running the project.

``` cmd
npx ng serve -o
```

Note: If you have installed `Dynamic Web TWAIN` and have configured a valid `ProductKey` . You will have a working page to scan documents from your scanner now. Otherwise, you should see instructions on the page that guide you to install the library. [More info>>](/_articles/extended-usage/dynamsoft-service-configuration.md#installation-of-dynamic-web-twain-service).

## Official Sample

Check out the following sample project:

* [dwt-angular-advanced](https://github.com/dynamsoft-dwt/dwt-angular-advanced)
