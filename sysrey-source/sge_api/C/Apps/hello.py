import sge

sge.init()
sge.bg("blue")
sge.text("hello", "yellow", 3)
sge.space(20)

def hello():
    sge.text("you clicked me", "white", 2)

sge.button("click me", 200, 50, hello)
sge.run()
