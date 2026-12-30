import vibe.vibe;
import routes.pages;

void main()
{
    auto router = new URLRouter;
    registerPageRoutes(router);

    auto settings = new HTTPServerSettings;
    settings.port = 8080;
    settings.bindAddresses = ["0.0.0.0"];
    //settings.bindAddresses = ["127.0.0.1"];

    // Gestionnaire d'erreurs HTTP (dont les pages 404)
    settings.errorPageHandler = (HTTPServerRequest req, HTTPServerResponse res, HTTPServerErrorInfo error) @safe {
        res.statusCode = error.code;

        if (error.code == HTTPStatus.notFound)
        {
            res.render!("404.dt", req, error);
            return;
        }

        // Optionnel : affiche un message simple pour les autres erreurs (500, 403, etc.)
        res.writeBody(error.message);
    };

    listenHTTP(settings, router);
    runApplication();
}
