FROM debian:bookworm

ARG rage_VERSION
ARG BUILD_VERSION
ARG FULL_VERSION
ARG ARCH
ARG EXTRA_DEPENDS
ARG RAGE_RELEASE

RUN mkdir -p /output/usr/share/doc/rage /output/DEBIAN

# Upstream's .deb, extracted by build_debian.sh: usr/bin, man pages and the
# bash/zsh/fish/elvish completions (its duplicate man1/man1 and doc dir removed)
COPY ${RAGE_RELEASE}/usr /output/usr/
COPY output/DEBIAN/control /output/DEBIAN/
COPY output/DEBIAN/postinst /output/DEBIAN/postinst
COPY output/copyright /output/usr/share/doc/rage/
COPY output/changelog.Debian /output/usr/share/doc/rage/
COPY output/README.md /output/usr/share/doc/rage/

RUN sed -i "s/FULL_VERSION/${FULL_VERSION%_*}/" /output/usr/share/doc/rage/changelog.Debian \
 && gzip -9n /output/usr/share/doc/rage/changelog.Debian
RUN sed -i "s/rage_VERSION/$rage_VERSION/" /output/DEBIAN/control \
 && sed -i "s/BUILD_VERSION/$BUILD_VERSION/" /output/DEBIAN/control \
 && sed -i "s/SUPPORTED_ARCHITECTURES/$ARCH/" /output/DEBIAN/control \
 && sed -i "s/EXTRA_DEPENDS/$EXTRA_DEPENDS/" /output/DEBIAN/control

# Host umask leaks through COPY (trap 33): normalise the modes.
RUN chmod 755 /output/usr/bin/* /output/DEBIAN/postinst \
 && find /output/usr/share -type f -exec chmod 644 {} + \
 && find /output -type d -exec chmod 755 {} + \
 && chmod 644 /output/DEBIAN/control

RUN dpkg-deb --root-owner-group -Zxz --build /output /rage_${FULL_VERSION}.deb
