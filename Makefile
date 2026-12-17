PY = .venv/bin/python
.PHONY: build setup check test example audit
build:
	./build.sh
example:
	./build.sh --example
setup:
	python3 -m venv .venv
	$(PY) -m pip install -r requirements.txt
check:
	$(PY) scripts/check_assets.py
test:
	$(PY) -m unittest discover -s Tests -p 'test_*.py'
	./build.sh --example --test
audit:
	$(PY) scripts/check_public.py
