SHELL := /bin/bash
.DEFAULT_GOAL := help

MAKEFILE_ROOT := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
MAKEFILE_DIR := $(MAKEFILE_ROOT)/Makefile.d
export ROOT := $(MAKEFILE_ROOT)

include $(sort $(wildcard $(MAKEFILE_DIR)/*.mk))
