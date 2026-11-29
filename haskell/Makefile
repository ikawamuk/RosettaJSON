GHC ?= ghc

TEST_RUNNER := ./build/rosetta_json
TEST_MAIN := ../test/haskell/Main.hs
TEST_SUITE := ../JSONTestSuite

.PHONY: test
test: $(TEST_RUNNER) $(TEST_SUITE)
	TEST_RUNNER="$(TEST_RUNNER)" bash ../c/tests/run_test.sh

$(TEST_RUNNER): $(TEST_MAIN) Json.hs
	mkdir -p $(dir $@)
	$(GHC) --make -i. -outputdir $(dir $@) -o $@ $(TEST_MAIN)

$(TEST_SUITE):
	git clone https://github.com/nst/JSONTestSuite.git $@
