let check_encrypted_passwords key password =
  let key_derivation_of_string = function
    | "1" -> Crypt.Md5
    | _ -> raise (Invalid_argument "Invalid key derivation value!")
  in

  let encrypted_password = Shadow.encrypted_password_of_string password in
  let key_hash =
    let derivation = key_derivation_of_string encrypted_password.meth in
    Crypt.crypt ~derivation ~salt:encrypted_password.salt key
  in

  key_hash = password

let check_password key pw =
  if pw.Unix.pw_passwd = "!" || pw.pw_passwd = "" then
    failwith "The user cannot be login!";

  let password =
    if pw.pw_passwd = "x" then
      Shadow.of_file ()
      |> Shadow.find_by_username pw.pw_name
      |> Shadow.get_password
    else pw.pw_passwd
  in

  check_encrypted_passwords key password

let do_login pw =
  Unix.initgroups pw.Unix.pw_name pw.pw_gid;
  Unix.setgid pw.pw_gid;
  Unix.setuid pw.pw_uid;

  Unix.chdir pw.pw_dir;

  let ( => ) = Printf.sprintf "%s=%s" in

  Unix.execve pw.pw_shell [||]
    [| "HOME" => pw.pw_dir; "USER" => pw.pw_name; "LOGNAME" => pw.pw_name |]

let main ~username ~force =
  try
    let pw =
      try Unix.getpwnam username
      with Not_found -> failwith "Not found a user for login!"
    in

    if not force then begin
      let key = Getpass.getpass "Password: " in

      if not @@ check_password key pw then begin
        failwith "Invalid password!"
      end
    end;

    do_login pw
  with Unix.Unix_error (Unix.ENOENT, "chdir", path) ->
    Printf.eprintf "Failed to go to user's '%s' home directory!\n" path;
    exit 1

let () = Cli.run main
