module routes.pages;

import vibe.vibe;
import hibernated.core; // Nécessaire pour manipuler la Session ORM
import models;          // Importation de ta classe Contact
import db;              // Importation de sessionFactory (ta connexion PostgreSQL)

void registerPageRoutes(URLRouter router)
{
    router.get("/", &index);
    
    // Routes pour le formulaire de contact :
    // 1. GET affiche le formulaire
    router.get("/contact", &contact);
    // 2. POST reçoit et enregistre les données envoyées par le formulaire
    router.post("/contact", &submitContact);

    router.get("/about", &about);
    router.get("/help/helpme", &help);
    router.get("/mission", &mission);
}

private void index(HTTPServerRequest req, HTTPServerResponse res)
{
    res.render!("index.dt", req);
}

// ============================================================================
// AFFICHAGE DU FORMULAIRE DE CONTACT (GET)
// ============================================================================
private void contact(HTTPServerRequest req, HTTPServerResponse res)
{
    // Vérifie si l'URL contient "?sent=1" (après une soumission réussie)
    bool success = ("sent" in req.query) !is null;

    // On passe maintenant "req" ET "success" au template contact.dt
    res.render!("contact.dt", req, success);
}

// ============================================================================
// TRAITEMENT ET SAUVEGARDE DU FORMULAIRE (POST)
// ============================================================================
private void submitContact(HTTPServerRequest req, HTTPServerResponse res)
{
    // 1. Récupération des champs envoyés par le formulaire HTML
    string nomSaisi = req.form.get("nom", "");
    string emailSaisi = req.form.get("email", "");
    string messageSaisi = req.form.get("message", "");

    // 2. Création d'un nouvel objet Contact (entité ORM)
    auto nouveauContact = new Contact();
    nouveauContact.nom = nomSaisi;
    nouveauContact.email = emailSaisi;
    nouveauContact.message = messageSaisi;

    // 3. Enregistrement dans PostgreSQL via HibernateD
    // Utilisation de "auto" pour éviter le conflit de nom avec vibe.http.session.Session
    auto sess = sessionFactory.openSession();
    scope(exit) sess.close(); // Ferme proprement la session à la fin
    sess.save(nouveauContact);

    // 4. Redirection vers la page de contact avec "?sent=1" pour afficher la confirmation
    // et éviter le renvoi en double si l'utilisateur rafraîchit la page
    res.redirect("/contact?sent=1");
}

private void about(HTTPServerRequest req, HTTPServerResponse res)
{
    res.render!("about.dt", req);
}

private void help(HTTPServerRequest req, HTTPServerResponse res)
{
    res.render!("help/helpme.dt", req);
}

private void mission(HTTPServerRequest req, HTTPServerResponse res)
{
    res.render!("mission.dt", req);
}
