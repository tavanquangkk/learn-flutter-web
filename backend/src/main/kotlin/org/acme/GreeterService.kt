package org.acme

import io.quarkus.grpc.GrpcService
import io.grpc.stub.StreamObserver

@GrpcService
class GreeterService : GreeterGrpc.GreeterImplBase() {
    override fun sayHello(request: HelloRequest, responseObserver: StreamObserver<HelloReply>) {
        responseObserver.onNext(
            HelloReply.newBuilder()
                .setMessage("Hello " + request.name)
                .build()
        )
        responseObserver.onCompleted()
    }
}