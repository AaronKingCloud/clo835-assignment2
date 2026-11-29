### Aaron King ###
#Start image and leave out extra tools
#Keeps Image small
FROM python:3.12-slim
#Create /app inside image and makes current folder
WORKDIR /app
#Copy apps/python from VM into /app
COPY apps/python/ .
EXPOSE 8080
#command that runs when container starts from this image
CMD ["python3", "app.py"]
