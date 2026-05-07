package coroutines

import std.collection.*
import std.sort.*
import std.sync.*
import std.time.*

struct TaskStats {
    public var taskTime: Duration
    public var waitTime: Duration
    public init(taskTime: Duration, waitTime: Duration) {
        this.taskTime = taskTime
        this.waitTime = waitTime
    }
}

struct HandlerResult<T> {
    public var answers: Array<T>
    public var time: Duration
    public var taskStats: Array<TaskStats>
    public init(time: Duration, answers: Array<T>, taskStats: Array<TaskStats>) {
        this.time = time
        this.answers = answers
        this.taskStats = taskStats
    }
}

struct Handler<U, T> {
    var tasks: ArrayList<(U) -> T>
    var args: ArrayList<U>
    public init(tasks: ArrayList<(U) -> T>, args: ArrayList<U>) {
        this.tasks = tasks
        this.args = args
    }

    public func run(): HandlerResult<T> {
        let preresult = ArrayList<(T, Int, TaskStats)>()
        let jobs = ArrayList<Future<Unit>>()
        let mtx = Mutex()
        var i = 0
        let before = MonoTime.now()
        let dataRestriction = Semaphore(3)
        for (task in tasks) {
            let iCopy = i
            jobs.add(spawn {
                let waitStart = MonoTime.now()
                dataRestriction.acquire()
                let waitEnd = MonoTime.now()
                let arg = args[iCopy]
                dataRestriction.release()
                let taskStart = MonoTime.now()
                let taskValue = task(arg)
                let taskEnd = MonoTime.now()
                synchronized(mtx) {
                    preresult.add((taskValue, iCopy, TaskStats(taskEnd - taskStart, waitEnd - waitStart)))
                }
            })
            i = i + 1
        }
        for (job in jobs) {
            job.get()
        }
        let after = MonoTime.now()
        let prepreresult = preresult.toArray()
        sort<(T, Int, TaskStats)>(prepreresult, by: {lhs, rhs => lhs[1].compare(rhs[1])})
        let result = prepreresult.map {it => it[0]}
        let stats = prepreresult.map {it => it[2]}
        return HandlerResult<T>(after - before, result, stats)
    }
}

main() {
    // let size = 5
    // let fibTasks = ArrayList<() -> Int>()
    // for (i in 5..size + 5) {
    //     fibTasks.add({=> nthPrime(i)})
    // }
    // let expectedResults = fibTasks.map {it => it()}.toArray()
    // let actualResults = Handler<Int>(fibTasks).run()
    // print(expectedResults)
    // print(actualResults)

    // print(nthPrime(5))
}
