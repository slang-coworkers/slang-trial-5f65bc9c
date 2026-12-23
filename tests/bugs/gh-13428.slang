//TEST(compute):COMPARE_COMPUTE(filecheck-buffer=CHECK):-cpu -output-using-type

// Regression test for https://github.com/shader-slang/slang/issues/13428
//
// In a local declaration with several declarators, an initializer that uses an
// earlier declarator of the same statement followed by `<` failed with E30015
// "undefined identifier": the parser's generic-application disambiguation
// speculatively checked the name before the statement's earlier declarators
// were in scope, and that check leaked its "undefined identifier" diagnostic.
// Only `<` routes through that speculative check, so every other use of the
// same name in the same place compiled. The undefined-name diagnostic now comes
// from the initializer's real check (see gh-13428-diag.slang).
//
// Inputs: [3 7 1 5 64].

//TEST_INPUT:ubuffer(data=[3 7 1 5 64], stride=4):name=inputs
RWStructuredBuffer<int> inputs;

//TEST_INPUT:ubuffer(data=[0 0 0 0 0 0 0 0 0 0 0 0], stride=4):out,name=outputBuffer
RWStructuredBuffer<int> outputBuffer;

struct S
{
    int x;
}

[numthreads(1, 1, 1)]
void computeMain()
{
    // The rows from the report: `<` after an earlier declarator of the same
    // statement, with every other spelling that already worked.
    int j = inputs[0], k = j < 2;
    int a = inputs[1], b = a + (j < 2);
    int c = inputs[2], d = (c) < 2;
    int e = inputs[3], f = e > 2;
    int e2 = inputs[3], f2 = 2 > e2;
    int g = inputs[3], h = g <= 2;
    int i = inputs[3], l = i << 1;
    int m = inputs[3], n = m;
    int o = inputs[3];
    int p = o < 2;
    int r = inputs[4] >> 3, s = r / 5, t = s < 2 ? 8 : 9;
    S u = S(inputs[2]), v = u.x < 2 ? S(inputs[1]) : S(inputs[0]);
    int w = inputs[0], y = w < 2 ? inputs[1] : inputs[2];

    // CHECK: 0
    // CHECK-NEXT: 7
    // CHECK-NEXT: 1
    // CHECK-NEXT: 1
    // CHECK-NEXT: 0
    // CHECK-NEXT: 0
    // CHECK-NEXT: 10
    // CHECK-NEXT: 5
    // CHECK-NEXT: 0
    // CHECK-NEXT: 8
    // CHECK-NEXT: 7
    // CHECK-NEXT: 1
    outputBuffer[0] = k;
    outputBuffer[1] = b;
    outputBuffer[2] = d;
    outputBuffer[3] = f;
    outputBuffer[4] = f2;
    outputBuffer[5] = h;
    outputBuffer[6] = l;
    outputBuffer[7] = n;
    outputBuffer[8] = p;
    outputBuffer[9] = t;
    outputBuffer[10] = v.x;
    outputBuffer[11] = y;
}
