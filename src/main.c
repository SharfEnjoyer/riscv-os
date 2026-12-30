extern void task_create  (void (*task)(void));
extern void kernel_start ();

int count_task1 = 0;
int count_task2 = 0;

void task1(void)
{
    while(1)
    {
        count_task1++;
    }
}

void task2(void)
{
    while(1)
    {
        count_task2++;
    }
}

int main(void)
{
    task_create(task1);
    task_create(task2);

    kernel_start();

    return 0;
}