# Toolchain
CC  ?= clang
CXX ?= clang++
LD  ?= ld.lld
INSTALL ?= install

# path macros
BIN_PATH := bin
OBJ_PATH := obj
SRC_PATH := src
DBG_PATH := debug
PREFIX ?= dist
LIBDIR ?= $(PREFIX)/lib

# flags
CXXFLAGS := -I$(SRC_PATH) -std=c++23 -fPIC -Wno-deprecated-declarations -Werror -c $(CXXFLAGS)
LDFLAGS := -Wall $(LDFLAGS) -Wfuse-ld=$(LD)

# compile macros
TARGET_NAME_DYNAMIC := nixregex

ifeq ($(DEBUG_MODE),1)
	CXXFLAGS := -DBUILD_DEBUG=1 -O -g $(CXXFLAGS)
	LDFLAGS := -O -g $(LDFLAGS)
else
	CXXFLAGS := $(CXXFLAGS) -O3
	LDFLAGS := $(LDFLAGS) -O3
endif

TARGET_DYNAMIC := $(BIN_PATH)/lib$(TARGET_NAME_DYNAMIC).so

# src files & obj files
SRC := plugin.cpp

OBJ := $(patsubst %.cpp, $(OBJ_PATH)/%.o, $(SRC))

# clean files list
CLEAN_LIST := $(TARGET_DYNAMIC) \
			  $(OBJ)

# default rule
default: makedir all

$(TARGET_DYNAMIC): $(OBJ)
	$(info $(NULL)  ELF     $(TARGET_DYNAMIC))
	@$(CXX) -shared -o $@ $(OBJ) $(LDFLAGS)

$(OBJ_PATH)/%.o: $(SRC_PATH)/%.cpp
	$(info $(NULL)  CXX     $< $@)
	@$(CXX) $(CXXFLAGS) -o $@ $<

# phony rules
.PHONY: envinfo
envinfo:

$(info Platform: $(shell uname -a))
$(info CXX: $(CXX))
$(info CXXFlags : $(CXXFLAGS))
$(info LDFlags: $(LDFLAGS))
$(info Targets: $(TARGET_DYNAMIC)) 

.PHONY: makedir
makedir:
	@mkdir -p $(BIN_PATH) $(OBJ_PATH)
	@mkdir -p $(sort $(dir $(OBJ))) $(BIN_PATH)

.PHONY: all
all: envinfo $(TARGET_DYNAMIC) 

.PHONY: install
install: default
	$(info $(NULL)  INSTALL $(DESTDIR)$(LIBDIR)/$(notdir $(TARGET_DYNAMIC)))
	@$(INSTALL) -d $(DESTDIR)$(LIBDIR)
	@$(INSTALL) -m 755 $(TARGET_DYNAMIC) $(DESTDIR)$(LIBDIR)/$(notdir $(TARGET_DYNAMIC))

.PHONY: clean
clean:
	@echo "  CLEAN $(CLEAN_LIST)"
	@rm -rf $(CLEAN_LIST)

