DOCKER=/usr/local/bin/docker
IMAGE=amazon-linux-systemd-ssh
VERSION=1.0
CONTAINER=azf
USER=ec2-user
SSHPORT=2222
PUBKEY=$$HOME/.ssh/id_rsa.pub

build:
	cp $(PUBKEY) ./key.pub
	$(DOCKER) build -t $(IMAGE):$(VERSION) .
	rm -f ./key.pub

clean: kill rm rmi

rmi:
	@-$(DOCKER) rmi $$($(DOCKER) images | grep "^$(IMAGE)" | awk '{print $$3}')

rm:
	@-$(DOCKER) rm -vf $$($(DOCKER) ps -a | grep "$(CONTAINER)$$" | tail -n 1 | awk '{print $$1}')

up:
	$(DOCKER) run -d --name $(CONTAINER) --privileged -v /sys/fs/cgroup:/sys/fs/cgroup:rw --cgroupns=host -p 2222:22 $(IMAGE):$(VERSION)

ps:
	@-$(DOCKER) ps | grep grep "$(CONTAINER)$$"

kill:
	@-$(DOCKER) kill $$($(DOCKER) ps -a | grep "$(CONTAINER)$$" | tail -n 1 | awk '{print $$1}')

logs:
	$(DOCKER) logs -f $(CONTAINER)

interactive:
	$(DOCKER) exec -ti $(CONTAINER) /bin/bash

ssh:
	ssh-keygen -f "$$HOME/.ssh/known_hosts" -R "[localhost]:2222"
	ssh -p $(SSHPORT)  ec2-user@localhost 
