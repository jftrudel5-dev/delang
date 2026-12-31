module db;

import std.process : environment; // Permet de lire les variables d'environnement en production
import hibernated.core;
import hibernated.dialects.pgsqldialect;
import ddbc;
import models;

// Variable globale qui servira à ouvrir des sessions ORM dans tes routes
SessionFactory sessionFactory;

// Fonction appelée une seule fois au démarrage du serveur dans app.d
void initDB() {
    // 1. Chaîne de connexion PostgreSQL :
    // En production (déploiement), le serveur lira la variable système DATABASE_URL.
    // En local (si DATABASE_URL n'existe pas), il utilisera l'URL par défaut ci-dessous.
    // Format : ddbc:pgnative://HOTE:PORT/NOM_BASE?user=UTILISATEUR,password=MOT_DE_PASSE
    string dbUrl = environment.get(
        "DATABASE_URL", 
        "ddbc:pgnative://127.0.0.1:5432/ma_base?user=postgres,password=mon_mot_de_passe"
    );

    // 2. Création d'un pool de 10 connexions simultanées pour gérer plusieurs visiteurs à la fois
  
    DataSource ds = createConnectionPool(dbUrl, null, 10);


    // 3. Enregistrement de tes modèles (ici Contact) dans le schéma de l'ORM
    EntityMetaData schema = new SchemaInfoImpl!(Contact);
    
    // 4. Sélection du dialecte SQL spécifique à PostgreSQL
    Dialect dialect = new PGSQLDialect();
    
    // 5. Création de la fabrique de sessions ORM
    sessionFactory = new SessionFactoryImpl(schema, dialect, ds);

    // 6. Création / mise à jour automatique de la table "contacts" dans PostgreSQL
    auto conn = ds.getConnection();
    scope(exit) conn.close(); // Garantit la fermeture propre de la connexion à la fin du bloc
    sessionFactory.getDBMetaData().updateDBSchema(conn, false, true);
}
