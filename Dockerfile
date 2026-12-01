FROM php:7.4-apache

# Set PHP configuration to production
RUN cp /usr/local/etc/php/php.ini-production /usr/local/etc/php/php.ini

# Enable rewrite; set ServerName to silence the AH00558 warning at start-up.
# mod_ssl is NOT enabled here: the entrypoint loads it only in the private
# notepad (MWN_TLS=1). The test makes the build fail early if a base image
# update ever drops the module files.
RUN a2enmod rewrite \
 && echo 'ServerName localhost' > /etc/apache2/conf-available/servername.conf \
 && a2enconf servername \
 && test -f /usr/lib/apache2/modules/mod_ssl.so \
 && test -f /usr/lib/apache2/modules/mod_socache_shmcb.so

# Import App
COPY .htaccess index.php search.php list.php \
     styles.css editor.js script.js token_badge.js favicon.ico notes.htaccess \
     .Longman_Communication_3000.txt ./

# Entrypoint: notes folder permissions + optional basic auth + optional HTTPS.
# COPY keeps the file mode of the checkout, which may lack the executable bit
# (e.g. after a download or a checkout with core.fileMode off), so the mode is
# set here. Windows line endings, if any, are stripped too.
COPY minimalist-web-notepad-entrypoint /usr/local/bin/minimalist-web-notepad-entrypoint
RUN sed -i 's/\r$//' /usr/local/bin/minimalist-web-notepad-entrypoint \
 && chmod 755 /usr/local/bin/minimalist-web-notepad-entrypoint
ENTRYPOINT ["/usr/local/bin/minimalist-web-notepad-entrypoint"]
CMD ["apache2-foreground"]

# 80 = plain HTTP (public notepad), 443 = HTTPS (private notepad, MWN_TLS=1)
EXPOSE 80 443
