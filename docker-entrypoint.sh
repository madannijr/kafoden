#!/bin/sh
# On crée ou met à jour les tables à partir des entités
php bin/console doctrine:schema:update --force --complete --no-interaction
# Puis on lance le site
exec apache2-foreground