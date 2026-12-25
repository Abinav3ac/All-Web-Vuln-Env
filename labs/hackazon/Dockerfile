# The upstream Hackazon image uses PHP 5.4 but omits BCMath, which its bundled
# GWT PHP library calls. Keep the intentionally old runtime and enable the
# missing extension at image build time.
FROM m4n3dw0lf/hackazon:latest

RUN docker-php-ext-install bcmath
