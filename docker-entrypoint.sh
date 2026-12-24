#!/bin/sh
# On crée ou met à jour les tables de la base
php bin/console doctrine:migrations:migrate --no-interaction
# Puis on lance le site
exec apache2-foreground