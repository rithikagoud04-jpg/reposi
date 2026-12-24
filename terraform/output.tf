resource "local_file" "seehere" {
  content         = var.content
  filename        = "${path.module}/seehere.txt"
  file_permission = "0644"
}
output "bucket_name" {
  value = aws_s3_bucket.demo2.bucket
}