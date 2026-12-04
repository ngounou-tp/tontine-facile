-- DjanguiBook — troisième nature de groupe : la boutique (« commerce »),
-- où un commerçant propose des achats par cotisations échelonnées.
--
-- Fichier séparé : une valeur ajoutée à un enum ne peut pas être utilisée
-- dans la transaction qui l'ajoute (contrainte, insert). Les fonctions de
-- la migration suivante s'en servent donc en toute sécurité.

alter type public.group_kind add value if not exists 'commerce';
