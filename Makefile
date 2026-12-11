#!/usr/bin/env make
SHELL := /bin/bash
LANG = C
BIN_LINUX_DIR ?= MIRRORS/BIN-LINUX
BIN_WINDOWS_DIR ?= MIRRORS/BIN-WINDOWS
BIN_DATA_DIR ?= MIRRORS/BIN-DATA

all: mirrors tests packaging

# requirements: aria2c
define call_aria2c
	aria2c --dir=$(1) --input-file=$(2) --continue --allow-overwrite=false --console-log-level=warn --auto-file-renaming=false --max-tries=3 --retry-wait=1 --timeout=3 --user-agent="Mozilla/5.0 (Windows NT 10.0; rv:68.0) Gecko/20100101 Firefox/68.0"
endef
.PHONY: test-comments test-shellcheck test-pylint test-ansible-lint
.PHONY: cleanup-aria2
cleanup-aria2:
	find $(BIN_LINUX_DIR) $(BIN_WINDOWS_DIR) $(BIN_DATA_DIR) -type f \( -name "*.meta4" -o -name "*.aria2" \) -delete

.PHONY: mirrors
mirrors: cleanup-aria2
	$(call call_aria2c,$(BIN_LINUX_DIR)/,bin-linux.urls.list)
	$(call call_aria2c,$(BIN_WINDOWS_DIR)/,bin-windows.urls.list)
	$(call call_aria2c,$(BIN_DATA_DIR)/,bin-data.urls.list)

tests: test-comments test-shellcheck test-ansible-lint test-pylint

test-shellcheck:
	for i in $$(find SCRIPTS/ -maxdepth 1 -type f); do \
		if grep '^#!/bin/bash' "$$i" >/dev/null; then \
		shellcheck "$$i"; fi; done

test-pylint:
	python3 -m venv --system-site-packages .venv
	.venv/bin/pip3 install wheel
	.venv/bin/pip3 install pylint==4.0.5 secretstorage==3.5.0 requests==2.33.1 caldav==3.2.0 icalendar==7.0.3 tqdm==4.67.3 send2trash==2.1.0 colorama==0.4.6 pyyaml==6.0.3 praw==7.8.2 markdown-it-py==4.2.0 beautifulsoup4==4.13.4 git+https://github.com/shaarli/python-shaarli-client@master
	.venv/bin/pylint --disable fixme,line-too-long,too-many-locals,consider-using-f-string,invalid-name --fail-under 9.91 --fail-on E,W \
		SCRIPTS/dashboard \
		SCRIPTS/file-sorter.py \
		SCRIPTS/gitea-issues \
		SCRIPTS/llamacpp-summarize

test-comments:
	for file in SCRIPTS/*; do \
	filetype=$$(file --brief --mime-type "$$file") && \
	if [[ "$$filetype" == "text/x-shellscript" ]]; then grep -q '^# Description:' "$$file" || { echo "FAIL: $$file"; exit 1; }; \
	elif [[ "$$filetype" == "text/x-script.python" ]]; then grep -q '^Description:' "$$file" || { echo "FAIL: $$file"; exit 1; }; \
	else true; \
	fi; \
	done

test-ansible-lint:
	cd ARCHIVE/ANSIBLE-COLLECTION/ && make

packaging:
	cd PACKAGING/ && make

clean:
	cd ARCHIVE/ANSIBLE-COLLECTION/ && make clean
	rm -rf .venv/

UPDATECLI_VERSION = 0.125.0

.PHONY: install_updatecli
install_updatecli:
	wget -q --continue https://github.com/updatecli/updatecli/releases/download/v$(UPDATECLI_VERSION)/updatecli_Linux_x86_64.tar.gz
	tar -xzf updatecli_Linux_x86_64.tar.gz updatecli
	rm updatecli_Linux_x86_64.tar.gz

.PHONY: test_updatecli
test_updatecli: install_updatecli
	./updatecli pipeline apply --config .updatecli.d/ --clean-git-branches=true

update-mirrors:
	git add bin*.urls.list
	git commit -m "update mirrors"
