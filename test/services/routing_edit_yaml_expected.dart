// What each edit of the routing pages writes into the profile of
// routing_edit_yaml_test.dart, byte for byte.
const expected = <String, String>{
  'add a rule': r'''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  browser:
    - RULE-SET,ads,REJECT
    - DOMAIN-SUFFIX,bank.example,DIRECT
    - MATCH,VPN
tun:
  include-package:
    - org.example.chat
    - org.example.mail
rules:
  - "IP-CIDR,192.168.0.0/16,DIRECT,no-resolve"
  - "DOMAIN,one.example.org,DIRECT"
  - "PROCESS-NAME,org.example.chat,VPN"
  - "SUB-RULE,(PROCESS-NAME,org.example.mail),browser"
  - "DOMAIN-SUFFIX,video.example.com,Work"
  - "DOMAIN-SUFFIX,news.example.org,VPN"
  - "GEOIP,RU,DIRECT"
  - "DOMAIN-SUFFIX,shop.example.net,REJECT"
  - "MATCH,VPN"
  - "MATCH,DIRECT"
dns: {enable: true} # kept
''',
  'add a rule at the top': r'''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  browser:
    - RULE-SET,ads,REJECT
    - DOMAIN-SUFFIX,bank.example,DIRECT
    - MATCH,VPN
tun:
  include-package:
    - org.example.chat
    - org.example.mail
rules:
  - "IP-CIDR,192.168.0.0/16,DIRECT,no-resolve"
  - "DOMAIN,one.example.org,DIRECT"
  - "PROCESS-NAME,org.example.chat,VPN"
  - "SUB-RULE,(PROCESS-NAME,org.example.mail),browser"
  - "DOMAIN-KEYWORD,tracker,REJECT"
  - "DOMAIN-SUFFIX,video.example.com,Work"
  - "DOMAIN-SUFFIX,news.example.org,VPN"
  - "GEOIP,RU,DIRECT"
  - "MATCH,VPN"
  - "MATCH,DIRECT"
dns: {enable: true} # kept
''',
  'add a rule for a list': r'''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  browser:
    - RULE-SET,ads,REJECT
    - DOMAIN-SUFFIX,bank.example,DIRECT
    - MATCH,VPN
tun:
  include-package:
    - org.example.chat
    - org.example.mail
rules:
  - "IP-CIDR,192.168.0.0/16,DIRECT,no-resolve"
  - "DOMAIN,one.example.org,DIRECT"
  - "PROCESS-NAME,org.example.chat,VPN"
  - "SUB-RULE,(PROCESS-NAME,org.example.mail),browser"
  - "DOMAIN-SUFFIX,video.example.com,Work"
  - "DOMAIN-SUFFIX,news.example.org,VPN"
  - "GEOIP,RU,DIRECT"
  - "RULE-SET,ads,REJECT"
  - "MATCH,VPN"
  - "MATCH,DIRECT"
dns: {enable: true} # kept
''',
  'add a rule to a scenario': r'''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  browser:
    - "RULE-SET,ads,REJECT"
    - "DOMAIN-SUFFIX,bank.example,DIRECT"
    - "DOMAIN,pay.example,DIRECT"
    - "MATCH,VPN"
tun:
  include-package:
    - org.example.chat
    - org.example.mail
rules:
  # safety first
  - IP-CIDR,192.168.0.0/16,DIRECT,no-resolve
  - DOMAIN,one.example.org,DIRECT
  - PROCESS-NAME,org.example.chat,VPN
  - SUB-RULE,(PROCESS-NAME,org.example.mail),browser
  - DOMAIN-SUFFIX,video.example.com,Work
  - "DOMAIN-SUFFIX,news.example.org,VPN" # quoted
  - GEOIP,RU,DIRECT
  - MATCH,VPN
  - MATCH,DIRECT
dns: {enable: true} # kept
''',
  'add a preset': r'''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  browser:
    - RULE-SET,ads,REJECT
    - DOMAIN-SUFFIX,bank.example,DIRECT
    - MATCH,VPN
tun:
  include-package:
    - org.example.chat
    - org.example.mail
rules:
  - "IP-CIDR,192.168.0.0/16,DIRECT,no-resolve"
  - "GEOIP,private,DIRECT,no-resolve"
  - "DOMAIN,one.example.org,DIRECT"
  - "PROCESS-NAME,org.example.chat,VPN"
  - "SUB-RULE,(PROCESS-NAME,org.example.mail),browser"
  - "DOMAIN-SUFFIX,video.example.com,Work"
  - "DOMAIN-SUFFIX,news.example.org,VPN"
  - "GEOIP,RU,DIRECT"
  - "MATCH,VPN"
  - "MATCH,DIRECT"
dns: {enable: true} # kept
''',
  'move a rule down': r'''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  browser:
    - RULE-SET,ads,REJECT
    - DOMAIN-SUFFIX,bank.example,DIRECT
    - MATCH,VPN
tun:
  include-package:
    - org.example.chat
    - org.example.mail
rules:
  - "IP-CIDR,192.168.0.0/16,DIRECT,no-resolve"
  - "DOMAIN,one.example.org,DIRECT"
  - "PROCESS-NAME,org.example.chat,VPN"
  - "SUB-RULE,(PROCESS-NAME,org.example.mail),browser"
  - "DOMAIN-SUFFIX,news.example.org,VPN"
  - "GEOIP,RU,DIRECT"
  - "DOMAIN-SUFFIX,video.example.com,Work"
  - "MATCH,VPN"
  - "MATCH,DIRECT"
dns: {enable: true} # kept
''',
  'move a rule up': r'''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  browser:
    - RULE-SET,ads,REJECT
    - DOMAIN-SUFFIX,bank.example,DIRECT
    - MATCH,VPN
tun:
  include-package:
    - org.example.chat
    - org.example.mail
rules:
  - "IP-CIDR,192.168.0.0/16,DIRECT,no-resolve"
  - "DOMAIN,one.example.org,DIRECT"
  - "PROCESS-NAME,org.example.chat,VPN"
  - "SUB-RULE,(PROCESS-NAME,org.example.mail),browser"
  - "GEOIP,RU,DIRECT"
  - "DOMAIN-SUFFIX,video.example.com,Work"
  - "DOMAIN-SUFFIX,news.example.org,VPN"
  - "MATCH,VPN"
  - "MATCH,DIRECT"
dns: {enable: true} # kept
''',
  'delete a rule': r'''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  browser:
    - RULE-SET,ads,REJECT
    - DOMAIN-SUFFIX,bank.example,DIRECT
    - MATCH,VPN
tun:
  include-package: [org.example.chat, org.example.mail]
rules:
  # safety first
  - IP-CIDR,192.168.0.0/16,DIRECT,no-resolve
  - DOMAIN,one.example.org,DIRECT
  - PROCESS-NAME,org.example.chat,VPN
  - SUB-RULE,(PROCESS-NAME,org.example.mail),browser
  - DOMAIN-SUFFIX,video.example.com,Work
  - GEOIP,RU,DIRECT
  - MATCH,VPN
  - MATCH,DIRECT
dns: {enable: true} # kept
''',
  'delete the safety rule': r'''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  browser:
    - RULE-SET,ads,REJECT
    - DOMAIN-SUFFIX,bank.example,DIRECT
    - MATCH,VPN
tun:
  include-package: [org.example.chat, org.example.mail]
rules:
  # safety first
  - DOMAIN,one.example.org,DIRECT
  - PROCESS-NAME,org.example.chat,VPN
  - SUB-RULE,(PROCESS-NAME,org.example.mail),browser
  - DOMAIN-SUFFIX,video.example.com,Work
  - "DOMAIN-SUFFIX,news.example.org,VPN" # quoted
  - GEOIP,RU,DIRECT
  - MATCH,VPN
  - MATCH,DIRECT
dns: {enable: true} # kept
''',
  'delete a rule of a scenario': r'''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  browser:
    - RULE-SET,ads,REJECT
    - MATCH,VPN
tun:
  include-package: [org.example.chat, org.example.mail]
rules:
  # safety first
  - IP-CIDR,192.168.0.0/16,DIRECT,no-resolve
  - DOMAIN,one.example.org,DIRECT
  - PROCESS-NAME,org.example.chat,VPN
  - SUB-RULE,(PROCESS-NAME,org.example.mail),browser
  - DOMAIN-SUFFIX,video.example.com,Work
  - "DOMAIN-SUFFIX,news.example.org,VPN" # quoted
  - GEOIP,RU,DIRECT
  - MATCH,VPN
  - MATCH,DIRECT
dns: {enable: true} # kept
''',
  'route a rule elsewhere': r'''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  browser:
    - RULE-SET,ads,REJECT
    - DOMAIN-SUFFIX,bank.example,DIRECT
    - MATCH,VPN
tun:
  include-package:
    - org.example.chat
    - org.example.mail
rules:
  - "IP-CIDR,192.168.0.0/16,DIRECT,no-resolve"
  - "DOMAIN,one.example.org,DIRECT"
  - "PROCESS-NAME,org.example.chat,VPN"
  - "SUB-RULE,(PROCESS-NAME,org.example.mail),browser"
  - "DOMAIN-SUFFIX,video.example.com,Work"
  - "DOMAIN-SUFFIX,news.example.org,REJECT"
  - "GEOIP,RU,DIRECT"
  - "MATCH,VPN"
  - "MATCH,DIRECT"
dns: {enable: true} # kept
''',
  'route a rule to a group': r'''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  browser:
    - RULE-SET,ads,REJECT
    - DOMAIN-SUFFIX,bank.example,DIRECT
    - MATCH,VPN
tun:
  include-package:
    - org.example.chat
    - org.example.mail
rules:
  - "IP-CIDR,192.168.0.0/16,DIRECT,no-resolve"
  - "DOMAIN,one.example.org,DIRECT"
  - "PROCESS-NAME,org.example.chat,VPN"
  - "SUB-RULE,(PROCESS-NAME,org.example.mail),browser"
  - "DOMAIN-SUFFIX,video.example.com,Work"
  - "DOMAIN-SUFFIX,news.example.org,VPN"
  - "GEOIP,RU,Work"
  - "MATCH,VPN"
  - "MATCH,DIRECT"
dns: {enable: true} # kept
''',
  'route an app': r'''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  browser:
    - RULE-SET,ads,REJECT
    - DOMAIN-SUFFIX,bank.example,DIRECT
    - MATCH,VPN
tun:
  include-package:
    - org.example.mail
    - org.example.chat
rules:
  - "IP-CIDR,192.168.0.0/16,DIRECT,no-resolve"
  - "DOMAIN,one.example.org,DIRECT"
  - "SUB-RULE,(PROCESS-NAME,org.example.mail),browser"
  - "PROCESS-NAME,org.example.chat,REJECT"
  - "DOMAIN-SUFFIX,video.example.com,Work"
  - "DOMAIN-SUFFIX,news.example.org,VPN"
  - "GEOIP,RU,DIRECT"
  - "MATCH,VPN"
  - "MATCH,DIRECT"
dns: {enable: true} # kept
''',
  'route a new app': r'''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  browser:
    - RULE-SET,ads,REJECT
    - DOMAIN-SUFFIX,bank.example,DIRECT
    - MATCH,VPN
tun:
  include-package:
    - org.example.chat
    - org.example.mail
    - org.example.maps
rules:
  - "IP-CIDR,192.168.0.0/16,DIRECT,no-resolve"
  - "DOMAIN,one.example.org,DIRECT"
  - "PROCESS-NAME,org.example.chat,VPN"
  - "SUB-RULE,(PROCESS-NAME,org.example.mail),browser"
  - "PROCESS-NAME,org.example.maps,VPN"
  - "DOMAIN-SUFFIX,video.example.com,Work"
  - "DOMAIN-SUFFIX,news.example.org,VPN"
  - "GEOIP,RU,DIRECT"
  - "MATCH,VPN"
  - "MATCH,DIRECT"
dns: {enable: true} # kept
''',
  'send an app to a scenario': r'''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  browser:
    - RULE-SET,ads,REJECT
    - DOMAIN-SUFFIX,bank.example,DIRECT
    - MATCH,VPN
tun:
  include-package:
    - org.example.mail
    - org.example.chat
rules:
  - "IP-CIDR,192.168.0.0/16,DIRECT,no-resolve"
  - "DOMAIN,one.example.org,DIRECT"
  - "SUB-RULE,(PROCESS-NAME,org.example.mail),browser"
  - "SUB-RULE,(PROCESS-NAME,org.example.chat),browser"
  - "DOMAIN-SUFFIX,video.example.com,Work"
  - "DOMAIN-SUFFIX,news.example.org,VPN"
  - "GEOIP,RU,DIRECT"
  - "MATCH,VPN"
  - "MATCH,DIRECT"
dns: {enable: true} # kept
''',
  'clear an app route': r'''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  browser:
    - RULE-SET,ads,REJECT
    - DOMAIN-SUFFIX,bank.example,DIRECT
    - MATCH,VPN
tun:
  include-package:
    - org.example.mail
rules:
  # safety first
  - IP-CIDR,192.168.0.0/16,DIRECT,no-resolve
  - DOMAIN,one.example.org,DIRECT
  - SUB-RULE,(PROCESS-NAME,org.example.mail),browser
  - DOMAIN-SUFFIX,video.example.com,Work
  - "DOMAIN-SUFFIX,news.example.org,VPN" # quoted
  - GEOIP,RU,DIRECT
  - MATCH,VPN
  - MATCH,DIRECT
dns: {enable: true} # kept
''',
  'reset the app routes': r'''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  browser:
    - RULE-SET,ads,REJECT
    - DOMAIN-SUFFIX,bank.example,DIRECT
    - MATCH,VPN
tun:
  include-package:
    - io.github.oviron.flint
rules:
  # safety first
  - IP-CIDR,192.168.0.0/16,DIRECT,no-resolve
  - DOMAIN,one.example.org,DIRECT
  - DOMAIN-SUFFIX,video.example.com,Work
  - "DOMAIN-SUFFIX,news.example.org,VPN" # quoted
  - GEOIP,RU,DIRECT
  - MATCH,VPN
  - MATCH,DIRECT
dns: {enable: true} # kept
''',
  'everything else blocked': r'''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  browser:
    - RULE-SET,ads,REJECT
    - DOMAIN-SUFFIX,bank.example,DIRECT
    - MATCH,VPN
tun:
  include-package:
    - org.example.chat
    - org.example.mail
rules:
  - "IP-CIDR,192.168.0.0/16,DIRECT,no-resolve"
  - "DOMAIN,one.example.org,DIRECT"
  - "PROCESS-NAME,org.example.chat,VPN"
  - "SUB-RULE,(PROCESS-NAME,org.example.mail),browser"
  - "DOMAIN-SUFFIX,video.example.com,Work"
  - "DOMAIN-SUFFIX,news.example.org,VPN"
  - "GEOIP,RU,DIRECT"
  - "MATCH,REJECT"
  - "MATCH,DIRECT"
dns: {enable: true} # kept
''',
  'everything else direct': r'''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  browser:
    - RULE-SET,ads,REJECT
    - DOMAIN-SUFFIX,bank.example,DIRECT
    - MATCH,VPN
tun:
  include-package:
    - org.example.chat
    - org.example.mail
rules:
  - "IP-CIDR,192.168.0.0/16,DIRECT,no-resolve"
  - "DOMAIN,one.example.org,DIRECT"
  - "PROCESS-NAME,org.example.chat,VPN"
  - "SUB-RULE,(PROCESS-NAME,org.example.mail),browser"
  - "DOMAIN-SUFFIX,video.example.com,Work"
  - "DOMAIN-SUFFIX,news.example.org,VPN"
  - "GEOIP,RU,DIRECT"
  - "MATCH,DIRECT"
  - "MATCH,DIRECT"
dns: {enable: true} # kept
''',
  'new scenario': r'''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  browser:
    - "RULE-SET,ads,REJECT"
    - "DOMAIN-SUFFIX,bank.example,DIRECT"
    - "MATCH,VPN"
  games:
    - "MATCH,VPN"
tun:
  include-package:
    - org.example.chat
    - org.example.mail
rules:
  # safety first
  - IP-CIDR,192.168.0.0/16,DIRECT,no-resolve
  - DOMAIN,one.example.org,DIRECT
  - PROCESS-NAME,org.example.chat,VPN
  - SUB-RULE,(PROCESS-NAME,org.example.mail),browser
  - DOMAIN-SUFFIX,video.example.com,Work
  - "DOMAIN-SUFFIX,news.example.org,VPN" # quoted
  - GEOIP,RU,DIRECT
  - MATCH,VPN
  - MATCH,DIRECT
dns: {enable: true} # kept
''',
  'rename a scenario': r'''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  web-pages:
    - "RULE-SET,ads,REJECT"
    - "DOMAIN-SUFFIX,bank.example,DIRECT"
    - "MATCH,VPN"
tun:
  include-package:
    - org.example.chat
    - org.example.mail
rules:
  - "IP-CIDR,192.168.0.0/16,DIRECT,no-resolve"
  - "DOMAIN,one.example.org,DIRECT"
  - "PROCESS-NAME,org.example.chat,VPN"
  - "SUB-RULE,(PROCESS-NAME,org.example.mail),web-pages"
  - "DOMAIN-SUFFIX,video.example.com,Work"
  - "DOMAIN-SUFFIX,news.example.org,VPN"
  - "GEOIP,RU,DIRECT"
  - "MATCH,VPN"
  - "MATCH,DIRECT"
dns: {enable: true} # kept
''',
  'scenario default direct': r'''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  browser:
    - "RULE-SET,ads,REJECT"
    - "DOMAIN-SUFFIX,bank.example,DIRECT"
    - "MATCH,DIRECT"
tun:
  include-package:
    - org.example.chat
    - org.example.mail
rules:
  # safety first
  - IP-CIDR,192.168.0.0/16,DIRECT,no-resolve
  - DOMAIN,one.example.org,DIRECT
  - PROCESS-NAME,org.example.chat,VPN
  - SUB-RULE,(PROCESS-NAME,org.example.mail),browser
  - DOMAIN-SUFFIX,video.example.com,Work
  - "DOMAIN-SUFFIX,news.example.org,VPN" # quoted
  - GEOIP,RU,DIRECT
  - MATCH,VPN
  - MATCH,DIRECT
dns: {enable: true} # kept
''',
  'scenario default to the main rules': r'''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  browser:
    - "RULE-SET,ads,REJECT"
    - "DOMAIN-SUFFIX,bank.example,DIRECT"
tun:
  include-package:
    - org.example.chat
    - org.example.mail
rules:
  # safety first
  - IP-CIDR,192.168.0.0/16,DIRECT,no-resolve
  - DOMAIN,one.example.org,DIRECT
  - PROCESS-NAME,org.example.chat,VPN
  - SUB-RULE,(PROCESS-NAME,org.example.mail),browser
  - DOMAIN-SUFFIX,video.example.com,Work
  - "DOMAIN-SUFFIX,news.example.org,VPN" # quoted
  - GEOIP,RU,DIRECT
  - MATCH,VPN
  - MATCH,DIRECT
dns: {enable: true} # kept
''',
  'delete an unused scenario': r'''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  browser:
    - RULE-SET,ads,REJECT
    - DOMAIN-SUFFIX,bank.example,DIRECT
    - MATCH,VPN
tun:
  include-package:
    - org.example.chat
    - org.example.mail
rules:
  # safety first
  - IP-CIDR,192.168.0.0/16,DIRECT,no-resolve
  - DOMAIN,one.example.org,DIRECT
  - PROCESS-NAME,org.example.chat,VPN
  - SUB-RULE,(PROCESS-NAME,org.example.mail),browser
  - DOMAIN-SUFFIX,video.example.com,Work
  - "DOMAIN-SUFFIX,news.example.org,VPN" # quoted
  - GEOIP,RU,DIRECT
  - MATCH,VPN
  - MATCH,DIRECT
dns: {enable: true} # kept
''',
  'tunnel mode: all apps but some': r'''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  browser:
    - RULE-SET,ads,REJECT
    - DOMAIN-SUFFIX,bank.example,DIRECT
    - MATCH,VPN
tun:
  {exclude-package: [org.example.bank]}
rules:
  - "IP-CIDR,192.168.0.0/16,DIRECT,no-resolve"
  - "DOMAIN,one.example.org,DIRECT"
  - "DOMAIN-SUFFIX,video.example.com,Work"
  - "DOMAIN-SUFFIX,news.example.org,VPN"
  - "GEOIP,RU,DIRECT"
  - "MATCH,VPN"
  - "MATCH,DIRECT"
dns: {enable: true} # kept
''',
  'tunnel mode: all apps': r'''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  browser:
    - RULE-SET,ads,REJECT
    - DOMAIN-SUFFIX,bank.example,DIRECT
    - MATCH,VPN
tun:
  {}
rules:
  # safety first
  - IP-CIDR,192.168.0.0/16,DIRECT,no-resolve
  - DOMAIN,one.example.org,DIRECT
  - PROCESS-NAME,org.example.chat,VPN
  - SUB-RULE,(PROCESS-NAME,org.example.mail),browser
  - DOMAIN-SUFFIX,video.example.com,Work
  - "DOMAIN-SUFFIX,news.example.org,VPN" # quoted
  - GEOIP,RU,DIRECT
  - MATCH,VPN
  - MATCH,DIRECT
dns: {enable: true} # kept
''',
  'both lists': r'''
proxy-groups:
  - {name: VPN, type: select, proxies: [DIRECT]}
tun:
  include-package:
    - org.example.chat
rules:
  - PROCESS-NAME,org.example.chat,VPN
  - MATCH,VPN
''',
  'back to selected apps': r'''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  browser:
    - RULE-SET,ads,REJECT
    - DOMAIN-SUFFIX,bank.example,DIRECT
    - MATCH,VPN
tun:
  {include-package: [org.example.chat, org.example.mail]}
rules:
  # safety first
  - IP-CIDR,192.168.0.0/16,DIRECT,no-resolve
  - DOMAIN,one.example.org,DIRECT
  - PROCESS-NAME,org.example.chat,VPN
  - SUB-RULE,(PROCESS-NAME,org.example.mail),browser
  - DOMAIN-SUFFIX,video.example.com,Work
  - "DOMAIN-SUFFIX,news.example.org,VPN" # quoted
  - GEOIP,RU,DIRECT
  - MATCH,VPN
  - MATCH,DIRECT
dns: {enable: true} # kept
''',
  'undo after another edit': r'''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  browser:
    - RULE-SET,ads,REJECT
    - DOMAIN-SUFFIX,bank.example,DIRECT
    - MATCH,VPN
tun:
  include-package:
    - org.example.chat
    - org.example.mail
    - org.x
rules:
  - "IP-CIDR,192.168.0.0/16,DIRECT,no-resolve"
  - "DOMAIN,one.example.org,DIRECT"
  - "PROCESS-NAME,org.example.chat,VPN"
  - "SUB-RULE,(PROCESS-NAME,org.example.mail),browser"
  - "PROCESS-NAME,org.x,REJECT"
  - "DOMAIN-SUFFIX,video.example.com,Work"
  - "DOMAIN-SUFFIX,news.example.org,VPN"
  - "GEOIP,RU,DIRECT"
  - "MATCH,VPN"
  - "MATCH,DIRECT"
dns: {enable: true} # kept
''',
  'undo of an app route': r'''
# my profile
mode: rule
proxies:
  - {name: node-a, type: trojan, server: a.example.com, port: 443, password: fake}
proxy-groups:
  - {name: VPN, type: select, proxies: [node-a, DIRECT]} # the exit
  - {name: Work, type: select, proxies: [node-a]}
rule-providers:
  ads: {type: http, behavior: domain, url: https://lists.example.com/ads.txt, path: ./ads.txt}
sub-rules:
  browser:
    - RULE-SET,ads,REJECT
    - DOMAIN-SUFFIX,bank.example,DIRECT
    - MATCH,VPN
tun:
  include-package:
    - org.example.chat
    - org.example.mail
rules:
  - "IP-CIDR,192.168.0.0/16,DIRECT,no-resolve"
  - "DOMAIN,one.example.org,DIRECT"
  - "PROCESS-NAME,org.example.chat,VPN"
  - "SUB-RULE,(PROCESS-NAME,org.example.mail),browser"
  - "DOMAIN-SUFFIX,video.example.com,Work"
  - "DOMAIN-SUFFIX,news.example.org,VPN"
  - "GEOIP,RU,DIRECT"
  - "DOMAIN,late.example,DIRECT"
  - "MATCH,VPN"
  - "MATCH,DIRECT"
dns: {enable: true} # kept
''',
};
