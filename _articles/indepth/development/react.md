---
layout: default-layout
needAutoGenerateSidebar: true
title: Dynamic Web TWAIN SDK Development - React Integration
keywords: Dynamic Web TWAIN, Documentation, Development, React Integration
breadcrumbText: React Integration
description: Dynamic Web TWAIN SDK Documentation React Integration Page
---

# Use Web TWAIN in React

[React](https://reactjs.org/) is a JavaScript library meant explicitly for creating interactive UIs. Follow this guide to learn how to implement `DWT` in a React application.

## Preparation

### Environment

- Node.js v22.14.0
- React 18.2.0
- TypeScript 5.3.3
- Vite 8.3.7
- Dynamic Web TWAIN 19.5.2

### Dynamic Web TWAIN prerequisites

- Obtain a valid trial or full license key. Replace `YOUR-PRODUCT-KEY` in `dwt.tsx` with your key before running the project.
- To scan from a local scanner, [install the Dynamic Web TWAIN Service](/_articles/extended-usage/dynamsoft-service-configuration.md#installation-of-dynamic-web-twain-service) on the computer running the browser.

## Create the Sample Project

### Create a React project using Vite:

Use `create-vite` 5.2.0 for its React 18 TypeScript template. The installation step below sets the Vite version to 8.3.7.

``` cmd
npm create vite@5.2.0 dwt-react -- --template react-ts
```

### Navigate to the project folder:

``` cmd
cd dwt-react
```

### Install dependencies and the required packages for DWT and NCP:

``` cmd
npm install --save-dev --save-exact typescript@5.3.3 vite@8.3.7 @vitejs/plugin-react@6.4.0 @typescript-eslint/eslint-plugin@8.79.0 @typescript-eslint/parser@8.79.0
```

``` cmd
npm install --save-exact react@18.2.0 react-dom@18.2.0 dwt@19.5.2 ncp@2.0.0
```

> `ncp` is used to copy static resources files.

## Configure the Project

Update `vite.config.ts` to adjust the chunk size warning limit for the Dynamic Web TWAIN SDK:

``` typescript
import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

export default defineConfig({
    plugins: [react()],
    build: {
        chunkSizeWarningLimit: 1500,
    },
})
```

> Note: This setting raises the warning limit to 1,500 kB without reducing the actual bundle size.

Open `package.json` and change `scripts` like this:

``` json
"scripts": {
   "copy-resources": "ncp node_modules/dwt/dist public/dwt-resources",
    "dev": "npm run copy-resources && vite",
    "build": "npm run copy-resources && tsc && vite build",
    "lint": "eslint src --ext ts,tsx --report-unused-disable-directives --max-warnings 0",
    "preview": "vite preview"
},
```

> Note: The change ensures the static files required to run `DWT` are copied over to the built project.

We can get these resource files in a few different ways. See our [resource loading guide](/_articles/general-usage/resource-loading.md) to see how to load resource files from our official SDK, CDNs, or package managers.

## Implementation

### Create the DWT Component

Create `src/dwt.tsx` with the following code:

``` tsx
import { useEffect, useRef } from 'react';
import Dynamsoft from 'dwt';
import type { WebTwain } from 'dwt/dist/types/WebTwain';

Dynamsoft.DWT.AutoLoad = false;
Dynamsoft.DWT.ProductKey = 'YOUR-PRODUCT-KEY';
Dynamsoft.DWT.ResourcesPath = '/dwt-resources';

function DWT() {
    const containerId = 'dwtcontrolContainer';
    const viewerStyle = { width: 300, height: 400 };
    const dwtObject = useRef<WebTwain | null>(null);

    useEffect(() => {
        let disposed = false;
        let started = false;
        queueMicrotask(() => {
            if (disposed) return;
            started = true;
            Dynamsoft.DWT.CreateDWTObject(
                containerId,
                (instance) => {
                    if (!disposed) dwtObject.current = instance;
                },
                (error) => {
                    if (!disposed) console.error(error.message);
                }
            );
        });

        return () => {
            disposed = true;
            dwtObject.current = null;
            if (started) Dynamsoft.DWT.DeleteDWTObject(containerId);
        };
    }, []);

    const acquireImage = async () => {
        const instance = dwtObject.current;
        if (!instance) return;

        try {
            await instance.SelectSourceAsync();
            if (dwtObject.current !== instance) return;
            await instance.AcquireImageAsync({ IfCloseSourceAfterAcquire: true });
        } catch (error) {
            console.error(error);
        }
    };

    return (
        <>
            <button onClick={acquireImage}>Scan</button>
            <div id={containerId} style={viewerStyle} />
        </>
    );
}

export default DWT;
```

> Note:
> * `containerId` identifies the viewer container. `CreateDWTObject` passes the initialized instance to the success callback.
> * Keep `StrictMode` enabled in `src/main.tsx`. Deferring creation lets React's extra development cleanup cancel the first setup. On unmount, the effect clears the reference and removes the instance.
> * Use `DeleteDWTObject(containerId)` to remove only this component's instance. Call [`Dynamsoft.DWT.Unload()`](/_articles/info/api/Dynamsoft_WebTwainEnv.md#unload) only when the entire application is done with DWT. It destroys all instances and disconnects from the Dynamic Web TWAIN Service.
> * `ProductKey` must be set to a valid trial or full key.
> * `ResourcesPath` points to the location of the static files mentioned in [Configure the project](#configure-the-project).

### Add the Component to `App.tsx`

Replace the contents of `src/App.tsx` with the following:

``` tsx
import './App.css';
import DWT from './dwt';

function App() {
    return <DWT />;
}

export default App;
```

### remove default styles
Clear the contents of the src/App.css and src/index.css files.

### Run the Application

``` cmd
npm run dev
```

Open the local URL printed by Vite. Once the viewer is ready, click **Scan** and select a scanner.

> Note: If you have installed `DWT` and have configured a valid `ProductKey`, you will have a working page to scan documents from your scanner now. Otherwise, you should see instructions on the page that guide you to install the library. [More info>>](/_articles/extended-usage/dynamsoft-service-configuration.md#installation-of-dynamic-web-twain-service)

## Official Samples

Check out the following sample project:

* [dwt-react-advanced](https://github.com/Dynamsoft/web-twain-react-advanced)
