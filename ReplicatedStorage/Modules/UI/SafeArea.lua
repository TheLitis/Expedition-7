--!strict

local GuiService = game:GetService("GuiService")

local SafeArea = {}

function SafeArea.apply(screenGui: ScreenGui): Frame
	local insetX, insetY = GuiService:GetGuiInset()
	local frame = screenGui:FindFirstChild("SafeAreaFrame") :: Frame?
	if not frame then
		frame = Instance.new("Frame")
		frame.Name = "SafeAreaFrame"
		frame.BackgroundTransparency = 1
		frame.Parent = screenGui
	end
	frame.Position = UDim2.new(0, insetX, 0, insetY)
	frame.Size = UDim2.new(1, -insetX * 2, 1, -insetY * 2)
	return frame
end

return SafeArea
