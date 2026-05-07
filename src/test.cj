package coroutines

import std.unittest.*
import std.unittest.testmacro.Assert
import std.unittest.testmacro.Test
import std.collection.*

func nthPrime(n: Int64) {
    var current = 3;
    var primeCounter = 1;
    while (true) {
        print(current)
        if (isPrime(current)) {
            primeCounter++
            if (primeCounter == n) {
                return n
            }
        }
        current++
    }
    return 0
}

func isPrime(n: Int64) {
    for (i in 2..n / 2) {
        if (n % i == 0) {
            return false
        }
    }
    return true
}

@Test[size in [ 5, 50, 100 ]]
func fibTest(size: Int) {
    let fibTasks = ArrayList<(Int) -> Int>()
    let fibArgs = ArrayList<Int>()
    let expectedResults = ArrayList<Int>()
    for (i in 2..size) {
        fibTasks.add({i => nthPrime(i)})
        fibArgs.add(i)
        expectedResults.add(nthPrime(i))
    }
    let result = Handler<Int, Int>(fibTasks, fibArgs).run()
    @Assert(expectedResults.toArray(), result.answers)
    @Assert(result.taskStats.size, expectedResults.size)
}
