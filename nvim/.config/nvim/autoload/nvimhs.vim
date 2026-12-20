" Share one Cornelis process across Agda buffers without building it via Stack.
function! nvimhs#start(dir, name, args) abort
  if a:name !=# 'cornelis'
    throw 'Unexpected plugin: ' . a:name
  endif

  if !exists('s:host') || jobwait([s:host], 0)[0] != -1
    let s:host = rpcstart('cornelis', [])
    call remote#host#Register('cornelis', '*', s:host)
  endif

  return s:host
endfunction
