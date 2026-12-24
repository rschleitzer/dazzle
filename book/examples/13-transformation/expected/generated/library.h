/* Generated from the model "library". Do not edit. */

/* Someone who wrote a book. */
struct author {
    long id;
    const char *name;
    const char *born;  /* optional */
};

/* One title of the library. */
struct book {
    long id;
    const char *title;
    struct author *author;
    long pages;  /* optional */
    const char *bought;  /* optional */
};
