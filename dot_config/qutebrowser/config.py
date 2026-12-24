config.load_autoconfig()
bw_cmd = (
    'spawn --userscript qute-bitwarden'
    ' --dmenu-invocation "/home/r5ne/.local/bin/fsel-dmenu --only-match --exit-if-empty"'
    ' --password-prompt-invocation "/home/r5ne/.local/bin/fsel-dmenu --prompt-only --password=*"'
    ' --auto-lock -1'
)

config.bind('<z><l>', bw_cmd)
config.bind('<z><u><l>', f'{bw_cmd} --username-only')
config.bind('<z><p><l>', f'{bw_cmd} --password-only')
config.bind('<z><o><l>', f'{bw_cmd} --totp-only')

