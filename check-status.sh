#!/bin/bash

CONTAINER_NAME="mongo_container"
DB_NAME="blog_db"

USER="charles"
PASS="123456789"

echo "----------------------------------------------------------"
echo "  VÉRIFICATION DU CONTENEUR : $CONTAINER_NAME"
echo "----------------------------------------------------------"

# 1. Vérification de l'utilisateur interne (Sécurité)
# Le but est de prouver qu'on n'est pas root
USER_ID=$(docker exec $CONTAINER_NAME id -u)
USER_NAME=$(docker exec $CONTAINER_NAME whoami)

if [ "$USER_ID" != "0" ]; then
    echo "[SUCCÈS] Sécurité : Le service tourne en tant que '$USER_NAME' (UID: $USER_ID)." 
else
    echo "[ERREUR] Sécurité : Le service tourne en ROOT ! (Non conforme)." 
    exit 1
fi

# 2. Vérification de la base de données et des données (Viabilité)
# On vérifie que la collection 'posts' contient bien nos 5 articles
COUNT=$(docker exec $CONTAINER_NAME mongosh -u $USER -p $PASS --quiet --eval "db.getSiblingDB('$DB_NAME').posts.countDocuments()")

if [ "$COUNT" -ge 5 ]; then
    echo "[SUCCÈS] Données : $COUNT articles trouvés dans la collection 'posts'." 
else
    echo "[ERREUR] Données : Impossible de trouver les articles ou base vide." 
    exit 1
fi

# 3. Test du Validateur de Schéma (Intégrité)
# On tente une insertion invalide (un string au lieu d'un int pour 'vues') 
echo "Test du JSON Schema Validator (doit rejeter l'insertion)..."
ERROR_CHECK=$(docker exec $CONTAINER_NAME mongosh -u $USER -p $PASS --quiet --eval "
db.getSiblingDB('$DB_NAME').posts.insertOne({
    titre: 'Post Invalide',
    auteur: 'Hacker',
    vues: 'PasUnNombre'
})" 2>&1)

if [[ $ERROR_CHECK == *"Document failed validation"* ]]; then
    echo "[SUCCÈS] Intégrité : L'insertion invalide a été rejetée par le schéma." 
else
    echo "[ERREUR] Intégrité : Le schéma n'a pas bloqué l'insertion invalide !" 
    exit 1
fi

echo "----------------------------------------------------------"
echo "  TOUS LES POINTS SONT CONFORMES "
echo "----------------------------------------------------------"