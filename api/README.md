
# Azure Storage Pathology Viewer back-end API/service

The back-end is implemented in Python and uses Pillow-SIMD for shrinking tiles (as needed), Aperio-to-sRGB color space conversion, and JPEG compression.

## Prerequisites

+ [Python 3.11](https://www.python.org/)
+ [Azure Functions Core Tools](https://learn.microsoft.com/azure/azure-functions/functions-run-local?pivots=programming-language-python#install-the-azure-functions-core-tools)
+ [Azure Developer CLI (AZD)](https://learn.microsoft.com/azure/developer/azure-developer-cli/install-azd)
+ To use Visual Studio Code to run and debug locally:
  + [Visual Studio Code](https://code.visualstudio.com/)
  + [Azure Functions extension](https://marketplace.visualstudio.com/items?itemName=ms-azuretools.vscode-azurefunctions)
  + The included .devcontainer/ is recommended
+ A Blob Storage container for slide images

## Install/build the dependencies

Some dependency artifacts are not in the source repository and need to be installed or built before deployment:
+ [Pillow-SIMD](https://github.com/uploadcare/pillow-simd)
  + and it's dynamically linked dependency: liblcms2.so
+ [the Azure SDK for C++](https://azure.github.io/azure-sdk-for-cpp/)
+ (a heavily modified fork of) [OpenSlide](https://openslide.org/)
  + and [OpenSlide Python](https://openslide.org/api/python/)

The `setup.sh` file will install or build these dependencies. Before running it, edit your system package repository sources in /etc/apt/sources.list.d/ and add the `bookwork-backports` suite to the main debian package repository.

The `setup.sh` script will copy the required dependencies into the src/ folder for deployment.

## App Settings

Edit the `CONTAINER_URL` value in `src/local.settings.json` and `infra/main.parameters.json` to contain the URL for the storage container where the slide images (will) reside.

You can also add a `DOMAINNAME` setting to `src/local.settings.json` and `infra/main.parameters.json` if you're fronting the Function App with API Management or Front Door. Be sure it matches the `iiifUri` setting in `../web/config.json` and the `cors/allowedOrigins` setting in `infra/main.parameters.json`.

## Test your app locally

1. To start the Functions host locally, run this in the virtual environment:

    ```shell
    func start
    ```

1. From your HTTP test tool in a new terminal (or from your browser), call the HTTP GET endpoint: <http://localhost:7071/image-service/info.json>

1. When you're done, press Ctrl+C in the terminal window to stop the `func.exe` host process.

## Source Code

The source code for all image-service functions is in the [`function_app.py`](src/function_app.py) code file. Azure Functions requires the use of the `@azure/functions` library.

## Deploy to Azure

Set appropriate parameter values in `infra/main.parameters.json`, then run this command to provision the function app, with any required Azure resources, and deploy your code:

```shell
azd up
```

You're prompted to supply these required deployment parameters:

| Parameter | Description |
| ---- | ---- |
| _Environment name_ | An environment that's used to maintain a unique deployment context for your app. |
| _Azure subscription_ | Subscription in which your resources are created.|
| _Azure location_ | Azure region in which to create the resource group that contains the new Azure resources. Only regions that currently support the Flex Consumption plan are shown.|

## End-to-end testing
Use the [sample web client](/web).

## Redeploy your code

You can run the `azd up` command as many times as you need to both provision your Azure resources and deploy code updates to your function app. 

>[!NOTE]
>Deployed code files are always overwritten by the latest deployment package.

## Clean up resources

When you're done working with your function app and related resources, you can use this command to delete the function app and its related resources from Azure and avoid incurring any further costs:

```shell
azd down
```
