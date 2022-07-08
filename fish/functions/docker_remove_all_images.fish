function docker_remove_all_images
    docker rmi -f (docker images -aq)
end
