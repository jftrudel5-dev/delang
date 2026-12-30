module routes.pages;

import vibe.vibe;

void registerPageRoutes(URLRouter router)
{
    router.get("/", &index);
    router.get("/contact", &contact);
    router.get("/about", &about);
    router.get("/help/helpme", &help);
    router.get("/mission", &mission);

}

private void index(HTTPServerRequest req, HTTPServerResponse res)
{
    res.render!("index.dt", req);
}

private void contact(HTTPServerRequest req, HTTPServerResponse res)
{
    res.render!("contact.dt", req);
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