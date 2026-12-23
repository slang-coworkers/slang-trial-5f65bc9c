//DIAGNOSTIC_TEST:SIMPLE(diag=diag):

// Regression test for https://github.com/shader-slang/slang/issues/13428
//
// The parser's generic-application disambiguation for `x < ...` checks the
// base expression speculatively, before the statement's earlier declarators
// are in scope, so that check stays silent: an initializer that uses an
// earlier declarator must compile (see gh-13428.slang), and a genuinely
// undefined name must still be reported, by the initializer's real check.

void main()
{
    int j = 1, k = q < 2;
//diag:            ^ undefined identifier
//diag:            ^ undefined identifier 'q'.
}
