PYTHON_VERSION ?= 3.11
VENV          := .venv
BIN          := $(VENV)/bin
export PATH    := $(CURTDIR)/$(BIN):$x(HOME)
MLFLOW_URI     ?= http://127.0.0.1:5000
