# This container build uses some special features of podman that allow
# a process executing as part of a container build to generate a new container
# image "from scratch".
#
# This container build uses nested containerization, so you must build with e.g.
# podman build --security-opt=label=disable --cap-add=all --device /dev/fuse <...>
#
# # Why are we doing this?
#
# Today this base image build process uses rpm-ostree.  There is a lot of things that
# rpm-ostree does when generating a container image...but important parts include:
#
# - auto-updating labels in the container metadata
# - Generating "chunked" content-addressed reproducible image layers (notice
#   how there are ~60 layers in the generated image)
#
# The latter bit in particular is currently impossible to do from Containerfile.
# A future goal is adding some support for this in a way that can be honored by
# buildah (xref https://github.com/containers/podman/discussions/12605)
#
# # Why does this build process require additional privileges?
#
# Because it's generating a base image and uses containerization features itself.
# In the future some of this can be lifted.

FROM quay.io/centos/centos:stream9 as builder
# skip gpgcheck due to gpgcheck="" in cachi2.repo
RUN dnf -y --nogpgcheck install rpm-ostree selinux-policy-targeted
ARG MANIFEST=centos-stream-tier1.yaml
COPY . /src
WORKDIR /src
RUN rm -vf /src/*.repo
# make locally cached deps cachi2.repo available in the build context
RUN cp -v /etc/yum.repos.d/*.repo /src
# ``rpm-ostree compose`` looks for repofiles in that same directory as the MANIFEST file is in
RUN --mount=type=cache,target=/workdir --mount=type=bind,rw=true,src=.,dst=/buildcontext,bind-propagation=shared \
      rpm-ostree compose image --cachedir=/workdir --format=ociarchive --initialize --image-config=centos-bootc-config.json ${MANIFEST} /buildcontext/out.ociarchive

FROM oci-archive:./out.ociarchive
# Need to reference builder here to force ordering. But since we have to run
# something anyway, we might as well cleanup after ourselves.
RUN --mount=type=bind,from=builder,src=.,target=/var/tmp --mount=type=bind,rw=true,src=.,dst=/buildcontext,bind-propagation=shared rm /buildcontext/out.ociarchive

# This is updated by renovate
LABEL redhat.compose-id="CentOS-Stream-9-20250122.0"

LABEL containers.bootc="1" \
      bootc.diskimage-builder="quay.io/centos/centos:stream9" \
      redhat.id="centos" \
      redhat.version-id="9"
