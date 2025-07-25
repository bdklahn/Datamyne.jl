module Datamyne

using URIs
using HTTP
using JSON3

const domain = "api.datamyne.com"

function get_api_token(env_var_name = "Datamyne_API_Token")
    key = get(ENV, env_var_name, nothing)
    if isnothing(key)
        @warn "No API token set in the $env_var_name environment variable. Please enter your API key."
        key = readline()
        ENV[env_var_name] = key
    end
    key
end

function get_uri(path::AbstractString="/frontend/REST/applications")
    @assert !isempty(path)
    path = joinpath("/", path)
    URI(; scheme="https", host=domain, path=path)
end

function get_data(uri::URI=get_uri())
    headers = [
        "Content-Type" => "application/json",
        ]
    data = JSON3.write((token=get_api_token(),))

    response = HTTP.post(uri, headers, data)
    if response.status != 200
        @error "HTTP request failed with status $(response.status): $(String(response.body))"
        return nothing
    end
    response.body |> String |> JSON3.read
end

end # module Datamyne
