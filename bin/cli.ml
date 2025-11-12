let username = ref ""
let force = ref false

let speclist =
  [
    ("-f", Arg.Set force, "");
    ("-u", Arg.Set_string username, "Username for login");
  ]

let run handle =
  try
    Arg.parse speclist ignore "Usage: tinylogin [-u USERNAME] [-f]";
    handle ~username:!username ~force:!force
  with Failure msg ->
    prerr_endline msg;
    exit 1
