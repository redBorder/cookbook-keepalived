cookbook-keepalived CHANGELOG
===============

## 3.1.7

  - Miguel Negrón
    - [f09f964] Merge pull request #40 from redBorder/improvement/#28026_cookbook_sbom_deps
  - manegron
    - [9905890] Add the cookbook dependencies and the installed packages to the SBOM

## 3.1.6

  - Miguel Negrón
    - [04a0a61] Merge pull request #39 from redBorder/improvement/#28023_actions_node24
  - manegron
    - [6cff4ce] Update the pinned actions to their Node 24 versions

## 3.1.5

  - Miguel Negrón
    - [85b40ee] Merge pull request #35 from redBorder/improvement/#27985_pin_ci_tools
  - manegron
    - [7a3c613] Pin the CI tools and restrict the workflow token

## 3.1.4

  - Miguel Negrón
    - [715e70f] Merge pull request #34 from redBorder/bugfix/#27916_apply_updated_notify_scripts
  - manegron
    - [715e70f] Run a notify script once when chef changes it

## 3.1.3

  - Miguel Negrón
    - [d253074] Merge pull request #33 from redBorder/bugfix/#27904_vip_redirect_survives_reloads
  - manegron
    - [d253074] Keep the REDIRECT of the virtual ips across the reloads of firewalld

## 3.1.2

  - Miguel Negrón
    - [a26da58] Merge pull request #32 from redBorder/feature/sbom
  - manegron
    - [a26da58] Generate the SBOM and the vulnerability report of each release

## 3.1.1

  - Miguel Negrón
    - [4c00b7c] Merge pull request #31 from redBorder/improvement/restart_on_failure
  - manegron
    - [4c00b7c] Merge pull request #31 from redBorder/improvement/restart_on_failure
    - [9332890] Restart keepalived when it dies

## 3.1.0

  - Juan Soto
    - [c3a2b0a] Add notify scripts for the redborder-syslog2kafka virtual ip
    - [d9e2566] Allow balancing the same port in UDP and TCP on a virtual ip

## 3.0.0

  - Miguel Negrón
    - [eb859a7] Merge pull request #24 from redBorder/improvement/#27039_split_brain_remediation
  - David Vanhoucke
    - [b774e48] introduce unicast and avoid empty postgresql.conf

## 2.0.0

  - manegron
    - [423a4ee] Fix UDP problem redirect between nodes all the time with some switches (sflow) after swapping IP

## 1.1.0

  - manegron
    - [2a7c045] Update cookbook

## 1.0.0

  - Miguel Negrón
    - [e2a50c7] Merge pull request #25 from redBorder/Improvement/#27136_replace_services_with_x2kafka
  - manegron
    - [e2a50c7] Merge pull request #25 from redBorder/Improvement/#27136_replace_services_with_x2kafka
    - [9bac279] Rename netflow2kafka and sflow2kafka
  - Juan Soto
    - [ebe24bd] Check udp balanced services with their /health endpoint when they have a health_port

## 0.4.2

  - manegron
    - [d4e673a] Upload cookbook only if opscode-erchef is active

## 0.4.1

  - ljblancoredborder
    - [ce1c365] rename of vip

## 0.4.0

  - nilsver
    - [98f83a5] only add disable to remove action
    - [8fbcfcf] fix lint
    - [e6a3dd6] if webui disabled, keepalived also disabled, so remove ip table rule

## 0.3.5

  - jnavarrorb
    - [cb6bb50] Remove executable permissions on non-executable files

## 0.3.4

  - Rafael Gomez
    - [af4524d] Add permissive rules for keepalived service management
    - [50d92f9] Enhance backup notification script to identify and update primary connection info based on active PostgreSQL nodes
    - [558400e] Using serf tags to pass it to rb_sync_from_master
    - [647375b] Using virtual ip as master
    - [3ea70c4] set_keepalived_permissive if postgresql vrrp is registered
    - [7f89792] Update notify posgresql without serf tags
    - [284dcaa] Deregister postgresql from node to re add it in consul
    - [eed9100] Remove master.postgresql.service from hosts deregistering virtual IP
    - [c11d0d7] do not execute notify_master_postgresql if postgres ip is not registred
    - [404d20f] rb_keepalived_master_notify_postgresql.sh is exectued each time keepalived.conf is changed
    - [e91284f] rb_sync_from_master.sh added
    - [5aa455d] Adding sync iface to internal virtual IPs insead of management
    - [e661c73] Update notify_postgresql.erb
    - 
  - David Vanhoucke
    - [eda657d] fix trigger file
    
## 0.3.3

  - nilsver
    - [5b91dc2] remove flush cache

## 0.3.2

  - Miguel Negrón
    - [59f224a] Merge pull request #12 from redBorder/bugfix/#20932_remove_netaddr
    - [6de3041] Remove NetAddr dependency

## 0.3.1

  - Miguel Negrón
    - [0aeeb4b] add notify master/backup script for sfacctd

## 0.3.0

  - Rafael Gomez
    - [54e7acd] Remove user login permissions to user keepalived

## 0.2.1

  - nilsver
    - [f0f1604] track sync interface fix

## 0.2.0

  - Miguel Negron
    - [9c39609] notify webui only for webui service

## 0.1.1

  - Miguel Negrón
    - [2cabb15] Add pre and postun to clean the cookbook

## 0.1.0

  - David Vanhoucke
    - [cfd2c8a] trigger notify scripts to add or remove iptables rules

## 0.0.2

  - Miguel Negrón
    - [09d3ee9] add keepalived logs
    - [0bb11e1] Update rpm.yml
    - [e95a3aa] Update README

This file is used to list changes made in each version of the ntp cookbook.

0.0.1
-----
- [David Vanhoucke dvanhoucke@redborder.com]
  - COMMIT_REF Initial release of cookbook keepalived

- - -
Check the [Markdown Syntax Guide](http://daringfireball.net/projects/markdown/syntax) for help with Markdown.

The [Github Flavored Markdown page](http://github.github.com/github-flavored-markdown/) describes the differences between markdown on github and standard markdown.
