void task1(void)
{
    while(1)
    {

    }
}

void task2(void)
{
    while(1)
    {

    }
}

int main(void)
{
    task_create(task1);
    task_create(task2);

    kernel_start();

    return 0;
}