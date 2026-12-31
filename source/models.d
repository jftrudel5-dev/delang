module models;

import hibernated.core;

@Table("contacts")
class Contact {
    @Id @Generated
    long id;

    @Column("nom", 100)
    string nom;

    @Column("email", 150)
    string email;

    @Column("message", 2000)
    string message;
}
