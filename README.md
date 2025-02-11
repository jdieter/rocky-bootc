# centos-bootc

This repository uses the [Fedora bootc base-image](https://gitlab.com/fedora/bootc/base-images)
as a git submodule, and defines the CentOS Stream images.

## More information

- <https://docs.fedoraproject.org/en-US/bootc/>
- <https://bootc-org.gitlab.io/documentation/>

## Build system information

The build system is maintained [in a Konflux pipeline](https://console.redhat.com/preview/application-pipeline/workspaces/centos-bootc/applications/centos-bootc-c9s).
The container image output is `quay.io/centos-bootc/centos-bootc:stream9`.
