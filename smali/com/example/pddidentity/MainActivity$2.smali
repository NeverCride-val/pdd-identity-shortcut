.class Lcom/example/pddidentity/MainActivity$2;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.source "MainActivity.java"


# instance fields
.field final synthetic this$0:Lcom/example/pddidentity/MainActivity;


# direct methods
.method constructor <init>(Lcom/example/pddidentity/MainActivity;)V
    .locals 0

    iput-object p1, p0, Lcom/example/pddidentity/MainActivity$2;->this$0:Lcom/example/pddidentity/MainActivity;
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    return-void
.end method


# virtual methods
.method public run()V
    .locals 1

    iget-object v0, p0, Lcom/example/pddidentity/MainActivity$2;->this$0:Lcom/example/pddidentity/MainActivity;
    invoke-virtual {v0}, Lcom/example/pddidentity/MainActivity;->finishAndRemoveTask()V
    return-void
.end method
