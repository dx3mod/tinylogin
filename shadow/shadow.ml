type t = record list
and record = { username : string; password : string }
and encrypted_password = { meth : string; salt : string; hash : string }

let find_by_username username = List.find (fun r -> r.username = username)
let get_password { password; _ } = password

let record_of_line line =
  match String.split_on_char ':' line with
  | username :: password :: _ -> { username; password }
  | _ -> raise (Invalid_argument line)

let of_channel ic = In_channel.input_lines ic |> List.map record_of_line

let of_file ?(path = "/etc/shadow") () =
  In_channel.with_open_text path of_channel

let encrypted_password_of_string password =
  match String.split_on_char '$' password with
  | [ _; meth; salt; hash ] -> { meth; salt; hash }
  | _ -> raise (Invalid_argument "invalid encrypted password syntax")

let encrypted_password_of_record { password; _ } =
  encrypted_password_of_string password
