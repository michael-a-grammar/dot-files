function docker_purge
    docker system prune -a --volumes
end
