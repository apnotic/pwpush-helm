CHART_DIR := charts/passwordpusher
HELM ?= helm

.PHONY: lint template ct-lint package clean

lint:
	$(HELM) lint $(CHART_DIR)

template:
	$(HELM) template pwpush $(CHART_DIR) >/dev/null
	$(HELM) template pwpush $(CHART_DIR) --set metrics.enabled=true --set ingress.enabled=true >/dev/null

ct-lint:
	ct lint --config ct.yaml --all --target-branch master

package:
	$(HELM) package $(CHART_DIR)

clean:
	rm -f *.tgz
	rm -f $(CHART_DIR)-*.tgz
