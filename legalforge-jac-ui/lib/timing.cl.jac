"""Small async/timing helpers used to animate the swarm stage."""

def:pub sleep(ms: int) -> any {
    resolver = lambda resolve: any {
        setTimeout(resolve, ms);
    };
    return new(Promise, resolver);
}
