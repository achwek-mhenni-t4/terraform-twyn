resource "aws_ecs_cluster" "main" {
    name = "twyn-dev-cluster"
}


data "template_file" "orchestrator" {
    template = file("./templates/ecs/twyn_dev_app.json.tpl")

    vars = {
        app_image      = var.app_image
        app_port       = var.app_port
        fargate_cpu    = var.fargate_cpu
        fargate_memory = var.fargate_memory
        aws_region     = var.aws_region
    }
}

resource "aws_ecs_task_definition" "orchestrator" {
    family                   = "orchestrator-task"
    network_mode             = "awsvpc"
    requires_compatibilities = ["FARGATE"]
    cpu                      = var.fargate_cpu
    memory                   = var.fargate_memory
    aws_region               = var.aws_region
    container_definitions    = data.template_file.orchestrator.rendered

 
}

resource "aws_ecs_service" "orchestrator" {
    name            = "orchestrator-service"
    cluster         = aws_ecs_cluster.main.id
    task_definition = aws_ecs_task_definition.orchestrator.arn
    desired_count   = var.desired_count
    launch_type     = "FARGATE"

    
    network_configuration {
        #security_groups  = [aws_security_group.ecs_tasks.id]
        #subnets          = aws_subnet.private.*.id
        assign_public_ip = false
    }



}