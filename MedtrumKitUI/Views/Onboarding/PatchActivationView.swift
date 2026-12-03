import LoopKitUI
import SwiftUI

struct PatchActivationView: View {
    @Environment(\.dismissAction) private var dismiss
    @ObservedObject var viewModel: PatchActivationViewModel

    var body: some View {
        GuidePage(content: {
            VStack {
                PatchStepFigure(assetName: "step_insert_needle")
                    .frame(height: 200)

                InstructionList(instructions: [
                    String(
                        localized: "Insert the cannula manually, then press the button below.",
                        comment: "Label text for step one of patch activation instructions"
                    ),
                    String(
                        localized: "Wait until activation is completed.",
                        comment: "Label text for step two of patch activation instructions"
                    )
                ])
                .disabled(viewModel.isActivating || viewModel.isFinished)
                .padding(.bottom, 8)
            }
            .accessibility(sortPriority: 1)
        }) {
            VStack {
                if !viewModel.activationError.isEmpty {
                    Text(viewModel.activationError)
                        .font(.footnote)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.red)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if viewModel.isActivating || viewModel.isFinished {
                    VStack {
                        ProgressIndicatorView(
                            state: viewModel.isFinished ? .completed : .indeterminantProgress
                        )
                        if viewModel.isFinished {
                            Text("Inserted", comment: "Label text indicating cannula insertion finished")
                                .bold()
                                .padding(.top)
                        }
                    }
                    .padding(.bottom, 8)
                }

                if viewModel.isFinished {
                    Button(action: { viewModel.continueButtonTapped() }) {
                        Text("Continue", comment: "Continue after cannula insertion")
                            .actionButtonStyle(.primary)
                    }
                } else {
                    Button(action: { viewModel.continueButtonTapped() }) {
                        Text(
                            viewModel.isActivating
                                ? String(localized: "Activating...", comment: "Patch activation in progress")
                                : String(localized: "Activate Patch", comment: "Patch activation action")
                        )
                        .actionButtonStyle(.primary)
                    }
                    .disabled(viewModel.isActivating)
                }
            }
            .transition(.opacity.combined(with: .move(edge: .bottom)))
            .padding()
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(String(localized: "Cancel", comment: "Cancel button title"), action: {
                    dismiss()
                })
                .disabled(viewModel.isActivating)
            }
        }
    }
}
