import SwiftUI
import EasyRouter

@main
struct ExampleApp: App {
    var body: some Scene {
        WindowGroup {
            RouterContext { rootRouter in
                Button("Begin") {
                    rootRouter.push(to: ButtonsScreenRoute().id)
                }
            }
            .routerRegisterRoute(ButtonsScreenRoute())
        }
    }

    private struct ButtonsScreenRoute: Route {
        @ViewBuilder func content(router: Router) -> AnyView {
            AnyView(
                List {
                    Section("DeepLink") {
                        // url: easyrouterexample://ButtonsScreenRoute
                        let deeplink = "easyrouterexample://\(ButtonsScreenRoute().id)"
                        Button("Push to deeplink") {
                            router.pushToDeeplink(deeplink)
                        }

                        Button("Replace with deeplink") {
                            router.replaceToDeeplink(deeplink)
                        }

                        Button("Present deeplink modal") {
                            router.presentToDeeplink(deeplink)
                        }

                        Button("Present deeplink fullscreen") {
                            router.presentFullScreenToDeeplink(deeplink)
                        }

                        Button("Replace root with deeplink") {
                            router.replaceRootDeeplink(deeplink)
                        }

                        Button("Replace app root with deeplink") {
                            router.replaceAppRootDeeplink(deeplink)
                        }

                        Button("Open Google's Link") {
                            router.openLink("https://www.google.com")
                        }

                        Button("Open app with deeplink (URL)") {
                            router.openAppWithDeeplink(URL(string: deeplink)!)
                        }
                    }

                    Section("DeepLink (URL)") {
                        Button("Push to deeplink (URL)") {
                            router.pushToDeeplink(URL(string: "arch://\(ButtonsScreenRoute().id)")!)
                        }

                        Button("Replace with deeplink (URL)") {
                            router.replaceToDeeplink(URL(string: "arch://\(ButtonsScreenRoute().id)")!)
                        }

                        Button("Present deeplink modal (URL)") {
                            router.presentToDeeplink(URL(string: "arch://\(ButtonsScreenRoute().id)")!)
                        }

                        Button("Present deeplink fullscreen (URL)") {
                            router.presentFullScreenToDeeplink(URL(string: "arch://\(ButtonsScreenRoute().id)")!)
                        }

                        Button("Replace root with deeplink (URL)") {
                            router.replaceRootDeeplink(URL(string: "arch://\(ButtonsScreenRoute().id)")!)
                        }

                        Button("Replace app root with deeplink (URL)") {
                            router.replaceAppRootDeeplink(URL(string: "arch://\(ButtonsScreenRoute().id)")!)
                        }
                    }

                    Section("Navigation") {
                        Button("Push to") {
                            router.push(to: ButtonsScreenRoute().id)
                        }

                        Button("Repalce with") {
                            router.replace(with: ButtonsScreenRoute().id)
                        }

                        Button("Repalce root with") {
                            router.replaceRoot(with: ButtonsScreenRoute().id)
                        }

                        Button("Repalce app root with") {
                            router.replaceAppRoot(with: ButtonsScreenRoute().id)
                        }

                        Button("Pop") {
                            router.pop()
                        }

                        Button("Pop to last occurence") {
                            router.pop(toLastOccurrence: ButtonsScreenRoute().id)
                        }

                        Button("Pop to first occurence") {
                            router.pop(toFirstOccurrence: ButtonsScreenRoute().id)
                        }

                        Button("Pop to root") {
                            router.popToRoot()
                        }

                        Button("Pop to app root") {
                            router.returnToAppRoot()
                        }
                    }

                    Section("Modal") {
                        Button("Present") {
                            router.present(ButtonsScreenRoute().id)
                        }

                        Button("Dismiss") {
                            router.dismiss()
                        }

                        Button("DismissAll") {
                            router.dismissAll()
                        }
                    }

                    Section("Full Screen Sheet") {
                        Button("Present") {
                            router.presentFullScreen(ButtonsScreenRoute().id)
                        }

                        Button("Dismiss") {
                            router.dismiss()
                        }

                        Button("DismissAll") {
                            router.dismissAll()
                        }
                    }

                    Section("Dynamic Views") {
                        Button("Push dynamic view") {
                            router.push { _ in
                                Text("Dynamic View Pushed!")
                                    .font(.largeTitle)
                                    .padding()
                            }
                        }

                        Button("Push dynamic view with router") {
                            router.push { router in
                                VStack(spacing: 20) {
                                    Text("Dynamic View with Router Access")
                                        .font(.headline)

                                    Button("Pop") {
                                        router.pop()
                                    }
                                    .buttonStyle(.borderedProminent)
                                }
                                .padding()
                            }
                        }

                        Button("Push with custom ID") {
                            router.push(id: "my-custom-view") { _ in
                                VStack(spacing: 20) {
                                    Text("View with Custom ID")
                                        .font(.title)

                                    Text("ID: my-custom-view")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)

                                    Button("Push same ID again") {
                                        router.push(id: "my-custom-view") { _ in
                                            Text("Same ID reused!")
                                                .font(.headline)
                                        }
                                    }
                                    .buttonStyle(.borderedProminent)
                                }
                                .padding()
                            }
                        }

                        Button("Present dynamic view") {
                            router.present { _ in
                                VStack(spacing: 20) {
                                    Text("Dynamic Modal")
                                        .font(.largeTitle)

                                    Button("Dismiss") {
                                        router.dismiss()
                                    }
                                    .buttonStyle(.bordered)
                                }
                                .padding()
                            }
                        }

                        Button("Present fullscreen dynamic view") {
                            router.presentFullScreen { router in
                                VStack(spacing: 20) {
                                    Text("Dynamic FullScreen")
                                        .font(.largeTitle)

                                    Button("Dismiss") {
                                        router.dismiss()
                                    }
                                    .buttonStyle(.bordered)
                                }
                                .padding()
                            }
                        }

                        Button("Replace with dynamic view") {
                            router.replace { _ in
                                VStack(spacing: 20) {
                                    Text("Dynamic Replace")
                                        .font(.title)

                                    Button("Go Back") {
                                        router.pop()
                                    }
                                }
                                .padding()
                            }
                        }

                        Button("Replace app root with dynamic view") {
                            router.replaceAppRoot { router in
                                VStack(spacing: 20) {
                                    Text("New App Root!")
                                        .font(.largeTitle)

                                    Button("Push Dynamic View") {
                                        router.push { _ in
                                            Text("Pushed from new root")
                                                .font(.headline)
                                        }
                                    }
                                    .buttonStyle(.borderedProminent)

                                    Button("Back to original") {
                                        router.push(to: ButtonsScreenRoute().id)
                                    }
                                    .buttonStyle(.bordered)
                                }
                                .padding()
                            }
                        }

                        Button("Replace app root with custom ID") {
                            router.replaceAppRoot(id: "custom-app-root") { router in
                                VStack(spacing: 20) {
                                    Text("Custom ID App Root")
                                        .font(.largeTitle)

                                    Text("ID: custom-app-root")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)

                                    Button("Push view") {
                                        router.push { _ in
                                            Text("New view")
                                        }
                                    }
                                    .buttonStyle(.borderedProminent)

                                    Button("Back to buttons") {
                                        router.push(to: ButtonsScreenRoute().id)
                                    }
                                    .buttonStyle(.bordered)
                                }
                                .padding()
                            }
                        }
                    }
                }
            )
        }
    }
}
