#include <nix/expr/primops.hh>
#include <nix/expr/value.hh>
#include <nix/util/util.hh>
#include <regex>
#include <string>
#include <vector>

static void prim_regexMatchAll(nix::EvalState& state, const nix::PosIdx pos, nix::Value** args, nix::Value& result) {
    std::string_view exprView = state.forceStringNoCtx(*args[0], pos, "while evaluating the first argument passed to regexMatchAll");
    std::string_view strView = state.forceStringNoCtx(*args[1], pos, "while evaluating the second argument passed to regexMatchAll");

    // Create a copy is easy, and im lazy
    std::string expr(exprView);
    std::string str(strView);

    std::regex regex(expr);
   
    std::sregex_iterator end;
    std::vector<std::smatch> matches;
    for (std::sregex_iterator it(str.begin(), str.end(), regex); it != end; it ++) {
        matches.push_back(*it);
    }

    nix::ListBuilder list = state.buildList(matches.size());

    for (const auto& [i, matchEntry] : nix::enumerate(list)) {
        auto& match = matches[i];
        nix::ListBuilder matchList = state.buildList(match.size());
    
        for (const auto& [i, groupVal] : nix::enumerate(matchList)) {
            if (!match[i].matched) {
                groupVal = &nix::Value::vNull;
            } else {
                nix::Value* val = state.allocValue();
                val->mkString(match[i].str(), state.mem);

                groupVal = val;
            }
        }

        nix::Value* mList = state.allocValue();
        mList->mkList(matchList);

        matchEntry = mList; 
    }

    result.mkList(list);
}

static nix::RegisterPrimOp primop_regexMatchAll({
    .name = "__regexMatchAll",
    .args = { "regex", "str" },
    .impl = prim_regexMatchAll
});

