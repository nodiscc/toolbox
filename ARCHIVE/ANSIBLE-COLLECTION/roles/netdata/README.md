# toolbox.netdata

This role will install and configure [Netdata](https://my-netdata.io/), a real-time, efficient, distributed performance and health monitoring system, and optional netdata modules/graphs:
 - [needrestart](https://github.com/nodiscc/netdata-needrestart)
 - [logcount](https://github.com/nodiscc/netdata-logcount)
 - [debsecan](https://github.com/nodiscc/netdata-debsecan)
 - [apt](https://github.com/nodiscc/netdata-apt)

[![](https://codeberg.org/nodiscc/toolbox/raw/branch/master/DOC/SCREENSHOTS/netdata-dashboard.png)](https://codeberg.org/nodiscc/toolbox/raw/branch/master/DOC/SCREENSHOTS/netdata-dashboard.png)

> [!WARNING]
> Using this role is no longer recommended. Deploy the [prometheus_exporter](https://codeberg.org/nodiscc/xsrv/src/branch/master/roles/prometheus_exporter) role to all your hosts instead, and setup a [prometheus](https://codeberg.org/nodiscc/xsrv/src/branch/master/roles/prometheus) + [grafana](https://codeberg.org/nodiscc/xsrv/src/branch/master/roles/grafana) instance to collect metrics from your hosts' exporters.
> - Netdata dashboard is now closed-source, proprietary software, and there is no alternative tool to exploit data returned by the netdata agent.
> - The Netdata dashboard now imposes an arbitrary limit to the number of monitored nodes unless on a paid, monthly subscription plan.
> - Upgrading from Netdata's previous, Free and Open-source releases silently leads to installing proprietary (since v1.41) and artifically limited (since v2.2) software.
> - The new limitations and license were not mentioned in the release notes
> - Netdata has been removed from Debian repositories.
> - Free and Open-Source versions of Netdata, and versions without this limitation, have been removed from Netdata's APT repositories
> - Netdata has repeatedly added dependencies or interactions with third-party cloud services in the dashboard (telemetry, features required a Netdata cloud subscription, ...) and misrepresenting itself as Free and Open-source software
> - [[1]](https://github.com/coreinfrastructure/best-practices-badge/issues/2153), [[2]](https://github.com/netdata/netdata/pull/18125), [[3]](https://github.com/netdata/netdata/discussions/16136), [[4]](https://community.netdata.cloud/t/suddenly-local-dashboard-is-limited-to-5-nodes/7111), [[5]](https://community.netdata.cloud/t/concerned-about-the-future-of-netdata-forced-sso-cloud/5771), [[6]](https://bugs.debian.org/cgi-bin/bugreport.cgi?bug=1107082), [[7]](https://bugs.debian.org/cgi-bin/bugreport.cgi?bug=1106233)

## Requirements/dependencies/example playbook

See [meta/main.yml](meta/main.yml)

```yaml
- hosts: my.CHANGEME.org
  roles:
    - nodiscc.xsrv.common # (optional) basic setup, hardening, firewall
    - nodiscc.xsrv.netdata
```

See [defaults/main.yml](defaults/main.yml) for all configuration variables


## Usage

- Netdata dashboard access: https://my.CHANGEME.org:19999 (or https://IP_ADDRESS:19999)
- When there is an abnormal condition on the host, an alarm will be raised in the alarms panel of the dashboard, and a mail will be sent to the server admin e-mail address, using the system's Mail Transfer Agent (see the [common](../common) role and `msmtp*` variables)

[netdata documentation](https://docs.netdata.cloud/)

#### Reboot hosts that have a pending Linux kernel upgrade

```bash
# using xsrv
$ TAGS=utils-autorestart xsrv deploy
# using ansible command-line tools
$ ansible-playbook playbook.yml --tags=utils-autorestart
```

- `debsecan` will send an email summary of possible security vulnerabilities in packages installed on the host to the system administrator, every time a new vulnerability is found or an existing one is fixed. For each reported CVE, you should try to determine if it is applicable to your specific configuration/threat model, and if necessary, whitelist it in `/var/lib/debsecan/whitelist`. A more thorough example of vulnerability analysis procedure can be found [here](https://old.reddit.com/r/debian/comments/10z4im0/security_updates_with_nodsa/j83hcst/). Below is an example whitelist file:

```
VERSION 0
CVE-2022-1897,
CVE-2022-3099,
```

### Integration with other roles/manual configuration

To install custom `httpcheck`/`x509check`/`portcheck`/`processes` module/alarm, create relevant files in `/etc/netadata/{go,python,health}.d/$module_name.conf.d/` and notify the `assemble netadata configuration` [handler](https://codeberg.org/nodiscc/xsrv/src/branch/master/roles/monitoring/handlers/main.yml) (`$module_name.conf` will be assembled from configuration fragments).


### Uninstallation

```yaml
# .venv/bin/ansible-playbook uninstall-netdata.yml
# uninstall-netdata.yml
- hosts: all
  become: true
  tasks:
    - name: stop netdata service
      systemd:
        name: netdata.service
        state: stopped
      register: stop_netdata
      failed_when:
        - stop_netdata.failed
        - 'not "Could not find the requested service netdata.service: host" in stop_netdata.msg'
    - name: uninstall netdata
      apt:
        state: absent
        package: netdata
        purge: true
    - name: remove netdata configuration and data
      file:
        state: absent
        path: "{{ item }}"
      loop:
        - /usr/libexec/netdata
        - /var/lib/netdata
        - /etc/netdata
        - /etc/ansible/facts.d/netdata.fact
        - /var/cache/netdata
        - /usr/share/netdata
        - /var/log/netdata
```

## Tags

<!--BEGIN TAGS LIST-->
```
netdata - setup netdata monitoring system
netdata-config - copy netdata configuration files
netdata-modules - setup custom netdata modules
netdata-needrestart - setup netdata needrestart module
netdata-logcount - setup netdata logcount module
netdata-debsecan - setup netdata debsecan module
netdata-apt - setup netdata apt module
utils-autorestart - (manual) reboot hosts if a Linux kernel upgrade is pending
utils-netdata-test-notifications - send test netdata notification
netdata-downtime - configure netdata downtime/silence schedules
```
<!--END TAGS LIST-->


## License

[GNU GPLv3](../../LICENSE)


## References

- https://stdout.root.sx/links/?searchtags=monitoring
