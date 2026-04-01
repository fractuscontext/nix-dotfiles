# webdav [port]: share the current folder over HTTPS with a throwaway password
{
  lib,
  stdenv,
  writeShellApplication,
  coreutils,
  gawk,
  openssl,
  dufs,
  iproute2,
}:
let
  # Local IP of the default route
  localIp =
    if stdenv.hostPlatform.isDarwin then
      "/usr/sbin/ipconfig getifaddr \"$(/sbin/route -n get default | awk '/interface:/ {print $2}')\""
    else
      "ip -4 route get 1.1.1.1 | awk '{for (i = 1; i < NF; i++) if ($i == \"src\") print $(i + 1)}'";
in
writeShellApplication {
  name = "webdav";
  runtimeInputs = [
    coreutils
    gawk
    openssl
    dufs
  ]
  ++ lib.optional stdenv.hostPlatform.isLinux iproute2;
  text = ''
    port="''${1:-8081}" user=claire dir=/tmp/webdav_burner
    pass=$(printf %06d $((0x$(openssl rand -hex 4) % 1000000)))
    ip=$(${localIp}) || ip=""
    [[ -n "$ip" ]] || { echo "Could not detect local IP. Are you connected to a network?" >&2; exit 1; }

    mkdir -p "$dir"
    openssl x509 -checkend 3600 -noout -in "$dir/webdav.crt" &>/dev/null ||
      openssl req -x509 -newkey rsa:2048 -nodes -days 7 -subj /CN=localhost \
        -keyout "$dir/webdav.key" -out "$dir/webdav.crt" 2>/dev/null

    echo "🌐 https://$ip:$port   👤 $user   🔑 $pass   (Ctrl+C to stop)"
    exec dufs . -A --bind 0.0.0.0 --port "$port" \
      --tls-cert "$dir/webdav.crt" --tls-key "$dir/webdav.key" \
      --auth "$user:$pass@/:rw"
  '';
}
