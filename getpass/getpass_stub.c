#define __USE_XOPEN
#include <unistd.h>
#include <string.h>

#include <caml/mlvalues.h>
#include <caml/memory.h>
#include <caml/alloc.h>
#include <caml/fail.h>

CAMLprim value ml_getpass(value prompt)
{
    CAMLparam1(prompt);
    CAMLlocal1(user_input);

    char *input = getpass(String_val(prompt));
    if (input == NULL)
        caml_failwith("failed to get password from user");

    user_input = caml_alloc_initialized_string(strlen_os(input), input);

    CAMLreturn(user_input);
}