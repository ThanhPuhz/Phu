--[[
    GAKHO HUB - FULL (Intro + Menu)
    - Intro dạng thẻ nhỏ ở giữa màn hình, KHÔNG phủ full màn hình
    - Chạy độc lập (gethui / CoreGui), tự scale cho mobile
    - Có pcall: lỗi thì tự dọn UI và vẫn mở menu chính
]]

local Players      = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService   = game:GetService("RunService")
local CoreGui      = game:GetService("CoreGui")

local C = {
    BG1   = Color3.fromRGB(6, 11, 24),
    BG2   = Color3.fromRGB(14, 26, 52),
    CYAN  = Color3.fromRGB(0, 229, 255),
    GREEN = Color3.fromRGB(57, 255, 136),
    RED   = Color3.fromRGB(255, 45, 85),
    WHITE = Color3.fromRGB(235, 245, 255),
    GRAY  = Color3.fromRGB(120, 145, 175),
}

local function make(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end

local function tween(obj, t, props, style, dir)
    local tw = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local function getParent()
    local ok, ui = pcall(function() return gethui and gethui() end)
    if ok and ui then return ui end
    if pcall(function() return CoreGui.Name end) then return CoreGui end
    return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function typeText(label, text, speed)
    for i = 1, #text do
        label.Text = text:sub(1, i)
        task.wait(speed)
    end
end

local W, H = 460, 300 -- kích thước thẻ

local function RunIntro(OnIntroDone)
    local alive = true

    local gui = make("ScreenGui", {
        Name = "GK_" .. tostring(math.random(100000, 999999)),
        IgnoreGuiInset = true,
        ResetOnSpawn = false,
        DisplayOrder = 999999,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, nil)
    pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
    gui.Parent = getParent()

    -- Khung giữ vị trí giữa màn hình + scale theo thiết bị
    local holder = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(W, H),
        BackgroundTransparency = 1,
    }, gui)
    local baseScale = make("UIScale", {}, holder)
    local cam = workspace.CurrentCamera
    local function rescale()
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        baseScale.Scale = math.clamp(math.min(vp.X / 700, vp.Y / 420), 0.6, 1.2)
    end
    rescale()
    if cam then cam:GetPropertyChangedSignal("ViewportSize"):Connect(rescale) end

    -- THẺ CHÍNH
    local card = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = C.BG1,
        BackgroundTransparency = 0.35, -- chỉnh độ trong suốt: 0 = đặc, 1 = trong hoàn toàn
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, holder)
    make("UICorner", {CornerRadius = UDim.new(0, 16)}, card)
    make("UIGradient", {Color = ColorSequence.new(C.BG2, C.BG1), Rotation = 90}, card)
    local border = make("UIStroke", {Thickness = 2, Color = C.CYAN, Transparency = 0.2}, card)
    local cardScale = make("UIScale", {Scale = 0}, card)
    tween(cardScale, 0.5, {Scale = 1}, Enum.EasingStyle.Back)

    -- HẠT BAY (trong thẻ)
    for _ = 1, 14 do
        local size = math.random(2, 3)
        local p = make("Frame", {
            Size = UDim2.fromOffset(size, size),
            Position = UDim2.fromScale(math.random(), 1.1),
            BackgroundColor3 = (math.random() > 0.85) and C.RED or C.CYAN,
            BackgroundTransparency = 0.5,
            BorderSizePixel = 0,
            ZIndex = 2,
        }, card)
        make("UICorner", {CornerRadius = UDim.new(1, 0)}, p)
        task.spawn(function()
            task.wait(math.random() * 2)
            while alive do
                local x = math.random()
                p.Position = UDim2.fromScale(x, 1.05)
                local t = math.random(30, 55) / 10
                tween(p, t, {Position = UDim2.fromScale(x, -0.05)}, Enum.EasingStyle.Linear)
                task.wait(t)
            end
        end)
    end

    -- TIA QUÉT
    local scan = make("Frame", {
        Size = UDim2.new(1, 0, 0, 2),
        BackgroundColor3 = C.CYAN,
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
        ZIndex = 5,
    }, card)
    make("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.5, 0),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, scan)
    task.spawn(function()
        while alive do
            scan.Position = UDim2.fromScale(0, 0)
            tween(scan, 2, {Position = UDim2.fromScale(0, 1)}, Enum.EasingStyle.Linear)
            task.wait(2.1)
        end
    end)

    -- LOGO
    local logo = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(W / 2, 70),
        Size = UDim2.fromOffset(100, 100),
        BackgroundTransparency = 1,
        ZIndex = 3,
    }, card)
    local logoScale = make("UIScale", {Scale = 0}, logo)

    local ring = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(94, 94),
        BackgroundTransparency = 1,
    }, logo)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, ring)
    local ringStroke = make("UIStroke", {Thickness = 3, Color = C.CYAN}, ring)
    local ringGrad = make("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(0.45, 0.2),
            NumberSequenceKeypoint.new(0.5, 1),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, ringStroke)

    for _, rot in ipairs({0, 45}) do
        local sq = make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(52, 52),
            Rotation = rot,
            BackgroundColor3 = C.CYAN,
            BackgroundTransparency = 0.85,
            BorderSizePixel = 0,
        }, logo)
        make("UIStroke", {Thickness = 2, Color = C.CYAN}, sq)
    end

    -- Chữ "G" dự phòng (hiện nếu không ID ảnh nào tải được)
    local gLabel = make("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(60, 60),
        BackgroundTransparency = 1,
        Text = "G",
        Font = Enum.Font.GothamBlack,
        TextSize = 36,
        TextColor3 = C.WHITE,
    }, logo)

    -- Ảnh logo gà mặc vest: tự thử lần lượt từng ID, cái nào tải được thì dùng
    local LOGO_IDS = {
        "135112935478831", -- Hình Ảnh (Image) của bạn
        "102851317173306", -- Đề Can (Decal) của bạn
    }
    local logoImg = make("ImageLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(78, 78),
        BackgroundColor3 = C.BG1,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Image = "",
        ImageTransparency = 0.99, -- gần như ẩn nhưng vẫn Visible để Roblox tải ảnh
        ScaleType = Enum.ScaleType.Crop,
        Visible = true,
        ZIndex = 2,
    }, logo)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, logoImg)
    local function tryImage(img)
        logoImg.Image = img
        local t0 = os.clock()
        while alive and not logoImg.IsLoaded and os.clock() - t0 < 2 do
            task.wait(0.1)
        end
        return logoImg.IsLoaded
    end

    -- ===== TẢI ẢNH QUA EXECUTOR (không phụ thuộc Roblox tải asset trong game) =====
    local HttpService = game:GetService("HttpService")
    -- Link thumbnail dự phòng của ảnh gà (lấy từ trang kiểm tra của bạn)
    local FALLBACK_THUMB = "https://tr.rbxcdn.com/180DAY-c26bd9f2d19bf69c3e204afa9b4aaba9/420/420/Image/Png/noFilter"

    local function httpGet(url)
        local ok, res = pcall(function() return game:HttpGet(url) end)
        if ok and type(res) == "string" and #res > 0 then return res end
        local req = (syn and syn.request) or (http and http.request) or http_request or request
        if req then
            local ok2, r = pcall(function() return req({Url = url, Method = "GET"}) end)
            if ok2 and type(r) == "table" and type(r.Body) == "string" and #r.Body > 0 then
                return r.Body
            end
        end
        return nil
    end

    -- ===== LOGO NHÚNG SẴN TRONG SCRIPT (không cần ID, không cần mạng) =====
    local LOGO_B64 = table.concat({
        "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAQDAwMDAgQDAwMEBAQFBgoGBgUFBgwICQcKDgwPDg4MDQ0PERYTDxAVEQ0NExoTFRcYGRkZDxIbHRsYHRYYGRj/",
        "2wBDAQQEBAYFBgsGBgsYEA0QGBgYGBgYGBgYGBgYGBgYGBgYGBgYGBgYGBgYGBgYGBgYGBgYGBgYGBgYGBgYGBgYGBj/wAARCADAAMADASIAAhEBAxEB/8QA",
        "HQAAAAYDAQAAAAAAAAAAAAAAAAECBQYHAwQICf/EAD8QAAIBAwIEBAMFBQcDBQAAAAECAwAEEQUhBhIxQQcTIlEyYXEIFEKBkRUjobHBJDNSYtHw8RZT4Rdj",
        "coKi/8QAGwEAAgMBAQEAAAAAAAAAAAAAAAQBAgMFBgf/xAAxEQACAgEDAwEHAwMFAAAAAAAAAQIRAwQhMQUSQSIGE1FhcZHBI6HwFEKBMoKx0fH/2gAMAwEA",
        "AhEDEQA/AOAaGd96A6UDUAHmiNJo80UAMbUDR0VABUKFHUgFQozQFAAApaIzyBFGWY4AolXmYKOpOKtPiPhPRbLhjhPXNK097V5ZZLa7y7MszKAyPkk4PxA9",
        "OnTas55FHYe0mhnqE5R4Tin/ALnRl4403T9P8AuHI20+3iv/AL6xjnWPlkaMxktlseoE8h3/AC61UlXj4zxhPDXhJYVYxPNOQOYNynlXbrnqScY+mM4qL8Yc",
        "F6PoHg5w5rKLjVr24cSus3MskfID8P4Srbbe9Z4p1FJ+R7quifv8ssaqMK/crahQoUwcMFCjxS1X3qGwEYpQFLCUoCosBAXalqtLCjHSlhdqiwEhayKKPlpQ",
        "FADcpFGRkUgdaWD0qzALlNDlxWYAbUmQbVFgY+9Ci60CamgCo6KjqQBR0VHUMDNapz38KDu4/nXQ8tt+0fBWy+P+x6hFMOdtiGBQ4IG49Qxvtk/KqX4DsNK1",
        "Djmzh1qSdLEHmkMBAbHTqenWuitN0OGx4X4o4ca9M/3b12smxDqOV43wN+hXYdDnFIaqfqpfA997J6TvwTlNbOS/av8AsZvE+wOo8NcG2DzpLyXILlYeQsSh",
        "35diBsNsY/Wo19oCOLT9L4Y0iF2ZUWaXbZSDyjIA/OrZv9Ik1TQtJmie1IS5Qh1Q/AVJGCMnGSDzZ79fZWv8DQ8UeJ2j65qlvDd6TpNriWKcBhLIz9GU9RgD",
        "OayxZfWr8HX6x0vvwZFi5m1f+KOMTR078UpaJxvrCWFutvarezLFCnSNQ5AUfIU0dq6idqz5ZOPbJx+AYFZQMikJWVRvVWyKABSgKAFKxVQoArIuxpIHvSqC",
        "BQo8UQo81NkjZRigKUBV2QLVqS52os0RqtAIodaBoxVwCoUdGB3oAAoChShVSR94SDDiFXUkYAG3zIrsDSrK7nvIL+4t4ljubGOGV8cwcopwScZUlSNunzrk",
        "ThyN4yskXMZJG2AHscAD3rqfw/OojQ7ewvbaW1ktXyYrlDkZJ/CdwQTn6HYb1zNVL1s+o+y2Nw0cV5bb/wAP+IkelwObb7rcQEyQHMIRhnYdR79e/bO2acbr",
        "zLPQJ5miPmGUOoTf08u/X/e9ZIkxq9rdskiKzEFgpwTv0HTfbI+lb3EcAWylWSVkJyyqTgrzA++Nj1FK43ueh6g6hfxOE+P9Cn4c8Q9T0ye5juWEvnCWPowk",
        "9Y+h9WKjIqX+KN81/wCK+syMhQRyiAKRjARQv9KiIFdyD9KbPiurUY55qHFv/kWmKyqMmsS9azpUMXQoDejA3owaPFQDABR/yofKjxQQDpQzRUKANBRSsUaj",
        "00dWbAQetAjb50ZHeh22oAx0KMjeiAqwAHXelUQG9Kzgjb9agkXBBJc3SQQjLyEKo9zSVUswQdTgCpRBpUM8Wn6/ooOEmRbm2JyYnBHT/Kev51i1DSpLTXWn",
        "WIC3XZSSOuNtvpWbmjfHhc2l8ze01hb6jb+WcchG2MYxXUfD11NrHDsOrTEpqL24icmQ4by9lYjclsEDPtjNcs2E/LfxSg8zRsDnPtXVnBmv6RqWjQvCB97M",
        "Yl+7DcM5ym3sdifkBnvXMzrc+q9Dl+iqXDJ9PdHSuGbm3isrWa8kYA3F1lWT8XLHj8fX8sYpuv5Zb3Q4pywkeRljliIBOw9OR889aVrDW1pZpb3kV1cQL6D5",
        "C85UcwLYX8WSCO5PatPXILt+ArqfgUwyXrWudPbPP5jAZRck/UA+5ANLRfqVHT1EYrFKbXLbvn+ccHH3ixFc6l4zcWXdtGs0NnOBNNCuEVQUiDH6sQPqagGK",
        "7Ms/s98Var9nu00VLJYeJtduEn1W81A+WLKNZZJWaTGSx5iFCjJYlcdNuafEmy4Y0jiuTh3hGB59P0tmtpNVlB57+ZdpJOpCpzAhVXYAdyc13YNVSPjOquWW",
        "U2uXf3IWnxYrYUitcbNWZSKsxYyilbUgUuqgwxQ+WaIdN6FBADQz3oe9ETRQGqnw0rvRDYUdSARG1F0pVEem9ACDvvRY360dAdasAAN6euG7Oa41QOioyKPX",
        "ztjb6d/5Uzd6s/hjTI7Xh6IbCSVRLK7LjGeg6Z29zWOafbE1xQ7mONnZW9qoW3giVJsLIFQLv2Jx7Zpo4vsTH6wceWHDqP8AEB/zUhgRYrhbSReSR27NkHHQ",
        "008ZM08crp8boc5/xDr/AAyaVi99zqYVWyIhpcqCfkOcke9Wd4VyT/8AqXp5hf1RsSCSdtj7GqpsnCzqNwQck+9X/wCDWnW7xPfPGzTSyeVGEBJYdex7bbfS",
        "s9Qqdntuh53/AE7S8fku/WZLmxtIrgRnmAEjeUwOE5B8cZGW264PMNiOlbPB10/E8slr61njubcKD6g0cjMrsBgdcAkkZ2pq4lvT/wBHzSOJ5BErt5TDKjII",
        "DK65HNgg4267Z6HX+z1qHJe3rrEEUFEjY4LyHcnfvgH/APQzSqpUzodS1EseCUUt0dT6Jp0ck01q0IMIHIFUZzj8P0H+tUd9qbwUu+MfD1rvQdIln1CwjaRL",
        "SPWDZwxoATzCFlMTt7jKHHRu1dFaETHbQuoDxohMnKQNyc9+tDW5Ix5koUFBs/Nv16inO6UYqSPmGR98mmeJckbRTNHIOVlJVh7EUa9aub7UPh/a8BePt8NJ",
        "t4YNH1aMajZxwQmOOPmJDoB02cHZdgCNhVMDrvT0ZKcVJCMk4umZR160sVjGexpYGBUkCu1DO1JJos7UIgMsKQx3oE0gt7mrAF2oqMUKgAURNHjFJPSgkT1F",
        "AfKgfrQFWIM1tBJc3UdvEMvIwVRnG5qx/wBpvpWrQ2UMg5Y0UYY/EMYwx7e+d9/lTBwtbWiRffpLXMqn0OW5iPcgDpWvrt6txey3EZ5uVBjb2/5pWb750O6d",
        "KKcmSxNQF3rkMTFYwGIw2zK3y+fuufcik8QTA27edsWHJIAd1YfCw/L9QflUM0zUmkkUyBOePB3XIbB70+arciSzDp6kb0KzerlHsT3weh6jvVJQadD+OcZe",
        "uJHodrg49Ix1rpHwMvdNutHl0+Xy4L23/tKSHI81MYZSR7dRt1Fc3YdCM777tVxeCEV1ecZQC2ufKA/jntjcnpWWp4TPT9AlH9THJ+L+xeHFE0Y4PfybdJll",
        "lVVmtxhowSeXOQDy75ON9+lPvhnYRaVqKLcIsbuiKyKSASAMADsWwSfkPzqLSC7gvE1XSvLuUeUm5tM5LcrkF9/SCeuNiPdqmWiFMxSXCgyLkrI4wBzHuR8Q",
        "xjYdenTIpG/B6DqmFSwvIns/uXpqnFlvZ8JlRJiURExkOVC5+KTbf5D29xUE1/xYe00ezujMJ4uXmMMPpYgDHUHlG5OfmDjmIzVTeIPHTm3u7ZZpBZWKGe9l",
        "G4kCjIQ9zjBwM4z2NVdwz4naD4hmPRn4cmtdSs2mvI70MGxGSECEgjJIbPTYjbbat4ynKLmuEeTjptLpvd4squU39kWJ9rbha+4o8B+H/ELTZJjbWDhru1jY",
        "tGsc+AsmPdWHLzdcNv8ALh/O9esXh1PYX/hhBw/PHLIz2jRShQrKIyxAPsDk7dN8V5z+NfhzP4d+IdzYxRyzae8sghv3vFujcNzEnnKqPLcAjKMMjrk9ad00",
        "012s8x1LT+51E4rhNorcHFZATisQpYNNHPFnpSSdqIk8tIJqADLUgnegTSCauBkHWlUS7ijPzqoBUk0o0k9KAEE71uadZNfXaxB1Ud+5/StaKN5Z1jjjaRic",
        "BV71N9FsJba15pDEmeqRDb8z1JquSfatuTTHDuY9adarbaYTGQHC8iADGB3P1qF3YK6hOQByt6eVht9KmouV8gIowQDmote26NeSDCMGboWGf4kbZrCOw7jj",
        "djVbRRxTelApbtzcxP8A4p1dQdGZSw/dyDKkdsdaKG0jtUMypyNjDENnHyrF+0W8oxRICpyH5vx+1Wluy+O4KqNfy2a0cjdQ2Mg5q2vCfQuJYL59T0fQ77Uf",
        "uC+dJHGEyAEJ9JIOTgg4G9VjptpqdxL9xsrMS87hhzHAUjuT/PNdtfZq0M6dp0gWZvvUy4k5fhLHJyB/vpSuoyRTUJeTrdO1k9P3ZYxtrbfijBwlYNxJod/r",
        "mmtyxyo0oR4ziJvLwQcjcYGcmnrRRHdaTYpBcGZlhJMsb+YkhbBD7bHJ/Lanl+FeM+CdR1Gx0e3szok9uwDq/K/mOWLqRjYb7H227VHtKOscPajA08NssgAZ",
        "olc4Ef8AhX5bY2zvSjSrbk9BDW5NU59m8aVIZeItBtLDRFuNbRXtruRoZJHGYkbBwJV68rKWBI6dfYVGOEOEuEOEvviaJpUUc15GUOL5rmRlJ/C7IoVcZwNy",
        "Scnpveiz8P8AFmnvFD5Fxb3XpmsptmCnBww2xgnIb37Deo8/BHDfDLtDZvb6Rb8x8+aafMvMR0wyk9yBuMA/mTtfh7GUJQnmTyw9S+6/nyLS8DLJNO4RYXEP",
        "PzKFdwebzFOScfQkj9KqH7VX2aLbjT77x/wcGg1qGPmvbeOMut4EGOcqmTzgfiAJxVx8Am10zRY1SRI7cHY/DzL12GT8j1PzNT2YPcObpecRsgKsCUYfNWG9",
        "OxbhjTXKPJ9UfvdXkl4bZ4pTwtb3Ulu5QtGxRijcwyPY0gGuoPtReHd9ccb6prug/dL97P8Af6nZLZR2+o2kbdJmEYAubc/94AlTs+K5dzinYTU1aORKLi6F",
        "5pJIxSc0RNXSKhE70VDNFVqA2UFE30pSEYwaJ8HpWYITSGpRNOGkW1zPeD7tGvN/3XGeT6DpmpbrclK2OOh6VIVEl2DBEwz5Y2eUfPuFqVxyoqiOJFUKMYC/",
        "DWpGiW0YQOzOfiZjkk+/zNbAdl/dp6WIzv8Ah+Z+dJym5O2ORiooZNZuWttRjVWZX5eZiGwdzjete4d1KsH5E2bDNn/f0xWHXC37bfBwAi4z32rHYTB7YRci",
        "qy/iDbkfn0rWtrN4tKjLdyvdiNecs2Cx2xjtgCsti1rGxgmSIv2Ibf6Z6ViltfOdZZHWFFGOuD9FA61qTxCG7ESqUCkY5uvvk1Vq1RvGT8E3s7xJGgSBBGg9",
        "JCjFdcfZtuTJxDaxFsKHBIPTua46014IpI4xOjNzBl9YJ+ldXfZ3nS313zM4GARj5iuVqI+uL+Y/gkvdST+B0lxJfSW/EWYELRF2LAdOUf61V2v67azWV9Ne",
        "2mjW8EjNyLfOSSQOiooyCce+akHiJx5oGgSMl3qFtBcSgxWySuF52PVt/bPWuXvEXiOLTOOtG0+G7W/AhaW4jWTmCyNICAR0GOUbdTk71m4SU209tx/o2KOb",
        "LFSdX+CRaNf6toutrrLiKZrJ452a3bzY7lCeVQGyvqwehwWIG+atW6401a74gFtZQ3F7ZysomktppEa07qsiFfhO+CU7EE561LP4b8Pz8OJLpmpvDOWWWW0l",
        "kkk5WByOWONSCoOdm27EjrU207U7PSVtZJbkC9FqqfefOAQqMZWQ7jP16fKm8WOSW7Oj1LVLNJNrdWiX6rrV3DqOm6e10YbmWOWYx84XMaAnACqObJG5JAro",
        "XRphe8PQSxS+fC8akFRuuR7VxJbcYLxL43zX8UTi30qze2WAXBmEuV5eeMAkDdsbfKuweACsfBGmy80qt93EzB/7xQfxfMe47VqpW2jj9a0Sw6bDkfL/ACQf",
        "xo8LNJ4+0JbwXM+j8S6WrSabrtoWSe3bG4PLuyHuvevMPjvhDibhHiiS34ltYhJclpoby25Wtrtc7yQuo5WXPUDGDsQDtXsdq3KSvnKpRvhmXp9D7VzV45eC",
        "L8UcMajd8EpaLeSkyXOlSqGt7uT/ABch2Sb/ANxOVj3Jq+HL2S7XweYyY+5Wjzc6Ukmt/WdG1TQNan0nWLKWzvIG5JIZRhlNN53rooUBRUfSiqwGdfrRk0la",
        "MepguQM9z0FZgbFjZy312IkGFA5nc7BR7k1KrF4VjMGnri3j2eY7c574pgskkvGGn2vMlv8AFK/Qvjufl7CpVDDHDaLGoCIgwP8AWl80vAxij5FB2QeaF5pD",
        "so9q2I4/KTyy/NO/qd87L/vp9a1hOIQDjmlI9Kew7f61k5XjiEecyyH1H+grFG7GLXoit3Hcgeh15R/9f+ajqkrNzKMnO2d6mmvQCTSAqgcyHIHy6H/WoeE5",
        "Tk5270zjexLXdFJDgTILYzlSXUfEcAD6DrSLU+YWVjzZ3z8610kC2jII0XJ+LuafOGbA3RMzISsYJO2c46Z9qrkfamPdPxSy5YxRp6bEkupFXJA984APua6e",
        "8FdetbKNrufU7a3ggj/fvO4UpjqfnmqPtuFop2aaGRkMZVmVvxEkbfpTaS9tqbgEkxyZTbcKen86SzJZa+Q7LTyxScH5OhPEteH+J+HtX4wl1DmvJJDDbI7E",
        "eXFgcgBGRynqQR1PUVX/AADpcepvEkMIZ4f7RdTtnnwoyqqRuMkY/Sogb66uIXsmlb7uFX09jgVP/B3UxbcUXenRyust5bkRqrBQ/L6uUjBzkA+1Y5JJtJHr",
        "/Z/TPFjlK9/HyHHw+4gHFerto+tWhuEljW5JU8kqSkkO8bbBebY46ZJG+cVn8UL3iPQrBeH1eyutLIyJmt0dpVHTnYYKOBsQR171FeCrp+HvF9pDHgQXTQrH",
        "JFlSAcBWTpj/AJqVcWXkvF2s6rpuoWFlaX8A8zzLIcqzcvYrgZPUA9dx1rWMlGzPL06WTNiy1cWt/qn/AOGHwLewTiu68+JhM9sPKlTOIyWUk/p/KvQbR7No",
        "9Bs1tGCNEoSNs55GAxgn2P8AWuBPA7hzVbnxfj0qCGb7pgS3LFCB5SkMT+eOUfM16EWSmwuIEIX7tdpy8p/xdsfwohxucj2vyr3uLGnuluKhuS9t5JjI9RXy",
        "z+FhuYz/ADU1XPidpvEkehftzglori9swXl0uclY9Rg/FHzDeOQdUcfCw32Jqwr948i8CkYPlXYXYqR8Mn1G1ak6tyOokHmAeYpI2YHuMe9VbpnkKOEfELWu",
        "APF7RbX/AKjkTTb2ZmtdN4mnjET21yOtlqSj4H9pR6WG+OtctcTcNaxwjxRd8P69Zva31q/K6N0IO4ZSNmUgggjYg10x9qvwxvODeJrrjnhqE/sLXVMWp23J",
        "zIkw3DEfXBDdQfzrnS84yv8AVeEIeH9cjTUVsl5dPu5SfvFouf7oP+KLr6Gzg7rjfPS0/wDpuL2FMnNPkjVChQpkyMinajCszgKMknAFJXrW1bTJalpwMzdI",
        "xj4T/i/0qjAf7JPuKR2ERBupPVMw35B7U5yNy8qkZReu/Wm3SoDDa/eJcmWXck9cdqcVUk5YdNz8z7Ulk5HMfBsWcKmczzkE/ExP8BW9DEWZ7iQYZhtn8IrX",
        "QbpFj/M1bbv+5YDueUYqnBfkbbpWlkAVc5zt8qj97YKrMRjm9l6VJJpAsjFB6R6aabjGCcczHoKtCe5O6WxHpU5RybZHWrI8NbFdR0u4j5QzRuG3A2Gf171X",
        "VypFwwIxVheEGsJp/Fb2E8mIrlCqgnYMRsf1xWmbeB2ujT7dT9U1+fwTO7tjbcPOqoUkjc55SCG5enTv/oKrW9mW71VpIzgkMuflnb+dWdxiklmk9zGP3Tgl",
        "QTk5+f1qpIi8kskinBDYzSa4O7roRqM3yx/laNbMKijJ7inLgu6S18RtHlYEr95jVhgnILY6CmaORWtVJ3Azt77068H20t3xxp8a4VVnWRiQCAoOTnJHtS6V",
        "HpcCjjxQa+F/sPeqiJeKdSmQzFhfShTy7g8+Wxk7YB2zmrE0jg1uIeKLbWfMuobLULOOG4KsObmC8rP9cqpqAatDHLqc9yJmD87ExCLlBYnmJHQ7nHb8u56X",
        "8MRHFwDpt5fQtdCQEs/KQyAHG25yB0/pWnLFus6iWm0NwdStV9mWN4X8NWHD+h3FvpEUAdXWS4c5MkuD1Lndh7Zq5rhBc6FJDGP3kJE0DfQ1WfCNza23EDxN",
        "yy206YWRexOwqz7Dy1gjDHKD0H/4kbVfHO1R8y1U5Tn3ydsbbq5X7tFqqKDFMDDcx+3cH+dN8UqhPu3nDEbZhcdSp3xW8yIl3dWPKGt7xTydsPjI/iP401Wy",
        "tHaLzggxsRnuB2/Q5rJy9RSK2GHjbQdK1/hHUNH1uFG0+9iMU4cDCEjZvy968sfE/gHUPDfxJv8Ahe/VyIW54JWH97EfhavW7UbeC+02a3liVlkjKNGd8gjB",
        "FcMfaF4Yl1nh6fQ9RVn4p4Vje5srlhltT0nO4z3eHIyOvKCab0mTtlXgwzRtX5OR6FGaKuoJilJzW1aQia8jjIJyeg71qp8YqRaFaYdp3GWxgD2rPI6RaKt0",
        "PduhADHGw6j+lZgedwqDA6D+ppDYKgAmssHKkTsQC7elBSbQ2mZBMvMQBt0Ge4FZZn8tVJ7Zb+grCFCsF+Ik4z70uUh5jjBAHKB8+5rNl0azozDfc9a1p1SN",
        "eSPBcDLuegrakDlOYMcudj7AU3zlcFQTjuc9aIlmM14o84OGJJ96FlcS2l7Fcwn1RsGGKz3UeYeUDLLv+VacfxZ9/lTN2hnTSaaceUXFr2vR69wVa6ipxKEx",
        "IF/xDG9QG1jPK3IMg7mlaRfLDwzqVtISSy5T2ydv61sWQVCkOdwAaRcXG0ei1urWV41xtf3FxQSW9sPM3BY4q2vCvRobCwm13UI41ef93al0YnG4ZxgjOBnb",
        "O+/tUAt7b9panaaYgAkdxgjc5NdOS6K1jwjHolnaRNDaQlOSQFufAyWKqDvzZ2wd/asf7j0Why+802O/p9v4ip9VsrmfiOKBJbadJZVEbKTnBx6SxJCnHQH3",
        "7Y26e0ixi0fRdMt0gAhjUwsudm+fyOaqvgXhGy1rjWM3KQW4tlFyIjHhlYKeVSx3OSSfoTVwQwX1ustg8Ylh5g6hxkqcbb9t6icu2NnH9pNYss4aaP8Abu/q",
        "x4msIrS+hnsuZUfB22yM9asXTbwy2Fu3MASoBX/MDUKhuoJ4oYxkBHHpPUKw/o2R+dSTT5kAW23PIAVI77jY1msivuR5KcW1TH9oI5rcyBRtg4A6Gm69UraG",
        "4i+F/i26U8W0YWKeI53TmU59q1IoQ0U4YErzAkewPt+dMOIt3UNcSPHGsqlWiZfQeu/da51+09wJrGoaZpniBwahbW9CkaRFXfzYjsyFejDGQR3BIrpQstt5",
        "sLZaNvWPkaiurRpNHcQZUxyIWCOvMCCPUMd/pVoelporLdUeSfFCaWOJZ5dHie3tZsSi0kBDWrH4oTnrynIB7jHfNM9Xt4+8HrpPENxJ+z0s5Q/OromY5EO4",
        "KuO31yO2RVE114StWItUzZtrWSQiRsJEOrt0/wDNSC11C3EZWI4ijGWc9zUbZmbYkkD51tafbSXk4gywiB5mx3+VVnG92TF1wSbT53vSZuiscL8gPat6Nh5j",
        "yE4WMYX6nvWpNLDpmn82VQY5AB1+gpsGoNcRRQrtlyzAfTAFL9tm/co8klgPOwZB6RgCsgRS3IBsMLn+dFZjECKSRlsnHtS2CxytNIQUDkH8hWMlRtFmvdke",
        "ayjqqhQPatFbQy3AZh6QMkU4KhlLkkkk5P1rbjsGOloMbyOwZv8AKp6fnkfpVLout9xha1dpvMC5Lb7DakNoyH94OZf8o6GplY6SJJUjI2I3Y7ZznFb1nocM",
        "qgnIjXbnG2fc/wBBUPI1wa4327or6a3aKNVCkKrAnbqc96f9LsmlDXDJnlyakuocMNG7o8QbnOG94+w/Ks2h2aW2ovp9yo8tPUJQM8w75+m9D4N45Lbk3uMF",
        "j50esQ6hb80UsTDfrykf0q++HLzirUbW1nutQdI5ieSSKJec8pBJVj8J71V+l6QbjXLuCJV5OfqD6SCQo/XI/Wrx8O7i0ttButPvuVZYX57c+4JA298bfxrH",
        "bu3G4a/NhjWOVD3FpcOiatp0NnFLHFM6I7B8secYJZu536/8VPormea6a1uGd35OVZO5wMgn57fnUb12KOLRLfU7QnnQKCPmpyD/AAxT3p119+eCePOJICze",
        "+ebGP0rPJFtibyuXqk7ZIbMjz4bpApjkOHI/AxAyP1HMPlt2qRWd6j30PIAOX0MR74yKr+e9FgZQ8hiDLgtnbOQQf13orziOPTL+G+DkxMFaTBxzAHcfUA5p",
        "T3TUqRMsiatlxWGoCULCD6mQEfqQaZdL4pjj4nl0q6lwz+tAe6n/AMg/xFM2laoLiNbiGTnCu4BU9tmx+hqk/GLji54K46s9UhZmht7rmcL+KKRQSPqNyPn9",
        "a6GK5JVyI5KjZ0jqMpCSQgkOmfLbrkgZA/PpVa+Imq3knhjdcS8MysNR0X+1PCq5ZkX4lI74G/0zTjoPG+m8QRabGt0vm6hZC4iYHrIhKNj81/iPeoNxHr91",
        "4feKVnrN5E83DGvj7rfMo5o4WbZJGXqBklD2+Gtqp2Y92xTfiNxzwz4gcBvZCaK1vng++WDth1YH+8gfG4ZWzgjcjffpXIN/pl9p07R3duyYPxdVP0NdHeJf",
        "DPB+n8S3l7wzr2mpBzkrZRsxY53BUAbZz3OKr5o0lHlsqyAjDKRnNdLDBdtoXld7n//Z",
    })

    local B64CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local function b64decode(data)
        local lookup = {}
        for i = 1, 64 do lookup[B64CHARS:byte(i)] = i - 1 end
        local out, n, buf, bits = {}, 0, 0, 0
        for i = 1, #data do
            local v = lookup[data:byte(i)]
            if v then
                buf = buf * 64 + v
                bits = bits + 6
                if bits >= 8 then
                    bits = bits - 8
                    local p2 = 2 ^ bits
                    n = n + 1
                    out[n] = string.char(math.floor(buf / p2) % 256)
                    buf = buf % p2
                end
            end
        end
        return table.concat(out)
    end

    local function loadEmbeddedLogo()
        if not writefile then return nil, "no-writefile" end
        if not getcustomasset then return nil, "no-getcustomasset" end
        local bytes = b64decode(LOGO_B64)
        if #bytes < 1000 then return nil, "decode-fail" end
        local fname = "gakho_logo.jpg"
        if not pcall(writefile, fname, bytes) then return nil, "write-fail" end
        local okc, asset = pcall(getcustomasset, fname)
        if not okc or not asset then return nil, "asset-fail" end
        return asset
    end

    local DEBUG_LOGO = false -- hiện mã trạng thái ở chân thẻ; đặt false khi xong
    local footer
    local function setDebug(msg)
        print("[GakhoHub] logo:", msg)
        if not DEBUG_LOGO then return end
        task.spawn(function()
            while not footer and alive do task.wait(0.1) end
            if footer then footer.Text = "GAKHO HUB  •  v1.0  •  " .. msg end
        end)
    end

    local function downloadLogo(id)
        if not writefile then return nil, "no-writefile" end
        if not getcustomasset then return nil, "no-getcustomasset" end
        local url
        local body = httpGet("https://thumbnails.roblox.com/v1/assets?assetIds=" .. id .. "&size=420x420&format=Png")
        if body then
            local okj, data = pcall(function() return HttpService:JSONDecode(body) end)
            if okj and type(data) == "table" and data.data and data.data[1] and data.data[1].imageUrl then
                url = data.data[1].imageUrl
            end
        end
        local png = httpGet(url or FALLBACK_THUMB)
        if not png and url then png = httpGet(FALLBACK_THUMB) end
        if not png then return nil, "http-fail" end
        if png:sub(2, 4) ~= "PNG" then return nil, "not-png" end
        local fname = "gakho_logo_" .. id .. ".png"
        if not pcall(writefile, fname, png) then return nil, "write-fail" end
        local okc, asset = pcall(getcustomasset, fname)
        if not okc or not asset then return nil, "asset-fail" end
        return asset
    end

    local function showLogo(src)
        logoImg.BackgroundTransparency = 0
        logoImg.ImageTransparency = 0 -- hiện ngay, rõ nét 100%
        gLabel.Visible = false
    end

    task.spawn(function()
        local lastReason = "?"
        -- Cách 1 (ưu tiên): ảnh nhúng sẵn
        local asset, reason = loadEmbeddedLogo()
        if asset then
            if tryImage(asset) then
                showLogo(asset)
                setDebug("ok-embed")
                return
            end
            lastReason = "embed-not-shown"
        else
            lastReason = reason
        end
        -- Cách 2: tải qua mạng bằng executor
        for _, id in ipairs(LOGO_IDS) do
            local a2, r2 = downloadLogo(id)
            if a2 and tryImage(a2) then
                showLogo(a2)
                setDebug("ok-net")
                return
            end
            lastReason = lastReason .. "/" .. tostring(r2 or "img")
        end
        setDebug("fail:" .. tostring(lastReason))
    end)

    task.spawn(function()
        while alive do
            ringGrad.Rotation = (ringGrad.Rotation + 4) % 360
            RunService.RenderStepped:Wait()
        end
    end)

    task.wait(0.3)
    tween(logoScale, 0.6, {Scale = 1}, Enum.EasingStyle.Back)
    task.wait(0.3)

    -- TIÊU ĐỀ + GLITCH
    local TY = 124
    local function titleLabel(color, z)
        return make("TextLabel", {
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.fromOffset(W / 2, TY),
            Size = UDim2.fromOffset(W, 34),
            BackgroundTransparency = 1,
            Text = "",
            Font = Enum.Font.GothamBlack,
            TextSize = 30,
            TextColor3 = color,
            ZIndex = z,
        }, card)
    end
    local tRed  = titleLabel(C.RED, 3)
    local tCyan = titleLabel(C.CYAN, 4)
    local tMain = titleLabel(C.WHITE, 5)
    tRed.TextTransparency, tCyan.TextTransparency = 1, 1

    local sub = make("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.fromOffset(W / 2, 162),
        Size = UDim2.fromOffset(W, 16),
        BackgroundTransparency = 1,
        Text = "",
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = C.CYAN,
        ZIndex = 3,
    }, card)

    local fullTitle = "GAKHO HUB"
    for i = 1, #fullTitle do
        local s = fullTitle:sub(1, i)
        tMain.Text, tRed.Text, tCyan.Text = s, s, s
        task.wait(0.06)
    end

    task.spawn(function()
        for _ = 1, 6 do
            tRed.TextTransparency, tCyan.TextTransparency = 0.3, 0.3
            tRed.Position  = UDim2.fromOffset(W / 2 + math.random(-4, 4), TY + math.random(-2, 2))
            tCyan.Position = UDim2.fromOffset(W / 2 + math.random(-4, 4), TY + math.random(-2, 2))
            task.wait(0.05)
            tRed.TextTransparency, tCyan.TextTransparency = 1, 1
            task.wait(0.07)
        end
        tRed.Position, tCyan.Position = tMain.Position, tMain.Position
    end)

    task.spawn(function() typeText(sub, "ANTI-CHEAT  •  HACKER SCANNER", 0.025) end)

    -- LOG + THANH TIẾN TRÌNH
    local status = make("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.fromOffset(W / 2, 244),
        Size = UDim2.fromOffset(W, 16),
        BackgroundTransparency = 1,
        Text = "",
        Font = Enum.Font.Code,
        TextSize = 12,
        TextColor3 = C.GREEN,
        ZIndex = 3,
    }, card)

    local barBg = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.fromOffset(W / 2, 262),
        Size = UDim2.fromOffset(260, 5),
        BackgroundColor3 = Color3.fromRGB(20, 32, 55),
        BorderSizePixel = 0,
        ZIndex = 3,
    }, card)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, barBg)
    local fill = make("Frame", {
        Size = UDim2.fromScale(0, 1),
        BackgroundColor3 = C.WHITE,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, barBg)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)
    make("UIGradient", {Color = ColorSequence.new(C.CYAN, C.GREEN)}, fill)

    footer = make("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.fromOffset(W / 2, 288),
        Size = UDim2.fromOffset(W, 14),
        BackgroundTransparency = 1,
        Text = "GAKHO HUB  •  v1.0",
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextColor3 = C.GRAY,
        ZIndex = 3,
    }, card)

    local steps = {
        "> Initializing Gakho core...",
        "> Loading anti-cheat modules...",
        "> Scanning memory & remote hooks...",
        "> Detecting exploit signatures...",
        "> Hacker radar online...",
    }
    local TOTAL = 3.6 -- tổng thời gian tải (giây), thanh chạy đều tốc độ
    tween(fill, TOTAL, {Size = UDim2.fromScale(1, 1)}, Enum.EasingStyle.Linear)
    local interval = TOTAL / #steps
    for _, line in ipairs(steps) do
        local t0 = os.clock()
        typeText(status, line, 0.012)
        task.wait(math.max(0, interval - (os.clock() - t0)))
    end

    -- ACCESS GRANTED
    typeText(status, "> ACCESS GRANTED", 0.02)
    tween(border, 0.3, {Transparency = 0})
    tween(logoScale, 0.5, {Scale = 1.12}, Enum.EasingStyle.Back)

    local flash = make("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = C.GREEN,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 20,
    }, card)
    make("UICorner", {CornerRadius = UDim.new(0, 16)}, flash)
    tween(flash, 0.15, {BackgroundTransparency = 0.8})
    task.wait(0.2)
    tween(flash, 0.4, {BackgroundTransparency = 1})
    task.wait(0.5)

    -- THU NHỎ + MỜ DẦN
    for _, d in ipairs(card:GetDescendants()) do
        local p
        if d:IsA("TextLabel") then
            p = {TextTransparency = 1, BackgroundTransparency = 1}
        elseif d:IsA("ImageLabel") then
            p = {ImageTransparency = 1, BackgroundTransparency = 1}
        elseif d:IsA("Frame") then
            p = {BackgroundTransparency = 1}
        elseif d:IsA("UIStroke") then
            p = {Transparency = 1}
        end
        if p then tween(d, 0.5, p) end
    end
    tween(card, 0.5, {BackgroundTransparency = 1})
    tween(border, 0.5, {Transparency = 1})
    tween(cardScale, 0.5, {Scale = 0.85}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    task.wait(0.6)

    alive = false
    gui:Destroy()
    if OnIntroDone then task.spawn(OnIntroDone) end
end

local function GakhoOpenMenu()
    local Players          = game:GetService("Players")
    local RunService       = game:GetService("RunService")
    local UserInputService = game:GetService("UserInputService")
    local TweenService     = game:GetService("TweenService")
    local StarterGui       = game:GetService("StarterGui")
    local CoreGui          = game:GetService("CoreGui")
    local LP = Players.LocalPlayer

    local M = {
        BG    = Color3.fromRGB(7, 12, 26),
        ROW   = Color3.fromRGB(10, 18, 36),
        CYAN  = Color3.fromRGB(0, 229, 255),
        GREEN = Color3.fromRGB(57, 255, 136),
        RED   = Color3.fromRGB(255, 69, 96),
        WHITE = Color3.fromRGB(235, 245, 255),
        GRAY  = Color3.fromRGB(150, 168, 192),
        OFF   = Color3.fromRGB(55, 66, 90),
        BTN   = Color3.fromRGB(0, 105, 125),
    }
    local W, H = 700, 420
    local alive = true
    local conns = {}
    local destroyMenu

    local function track(c) conns[#conns + 1] = c return c end
    local function mk(class, props, parent)
        local o = Instance.new(class)
        for k, v in pairs(props) do o[k] = v end
        o.Parent = parent
        return o
    end
    local function round(o, r)
        mk("UICorner", {CornerRadius = (r == "full") and UDim.new(1, 0) or UDim.new(0, r or 8)}, o)
    end
    local function tw(obj, t, props, style)
        TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
    end
    local function guiParent()
        local ok, ui = pcall(function() return gethui and gethui() end)
        if ok and ui then return ui end
        if pcall(function() return CoreGui.Name end) then return CoreGui end
        return LP:WaitForChild("PlayerGui")
    end
    local function notify(title, text)
        pcall(function()
            StarterGui:SetCore("SendNotification", {Title = title, Text = text, Duration = 4})
        end)
    end

    -- Dọn bản menu cũ nếu chạy lại script
    local genv = (getgenv and getgenv()) or _G
    if genv.GakhoMenuCleanup then pcall(genv.GakhoMenuCleanup) end

    -- ===== ẢNH NỀN NHÚNG SẴN (đã cắt sạch viền trắng) =====
    local BG_B64 = table.concat({
        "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",
        "/9k=",
    })

    local B64CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local function b64decode(data)
        local lookup = {}
        for i = 1, 64 do lookup[B64CHARS:byte(i)] = i - 1 end
        local out, n, buf, bits = {}, 0, 0, 0
        for i = 1, #data do
            local v = lookup[data:byte(i)]
            if v then
                buf = buf * 64 + v
                bits = bits + 6
                if bits >= 8 then
                    bits = bits - 8
                    local p2 = 2 ^ bits
                    n = n + 1
                    out[n] = string.char(math.floor(buf / p2) % 256)
                    buf = buf % p2
                end
            end
        end
        return table.concat(out)
    end
    local function loadAsset(fname, b64)
        if not (writefile and getcustomasset) then return nil end
        local ok, asset = pcall(function()
            writefile(fname, b64decode(b64))
            return getcustomasset(fname)
        end)
        if ok then return asset end
        return nil
    end
    local function existingAsset(fname)
        if not (isfile and getcustomasset) then return nil end
        local ok, r = pcall(function()
            if isfile(fname) then return getcustomasset(fname) end
            return nil
        end)
        if ok then return r end
        return nil
    end

    local bgAsset   = loadAsset("gakho_menu_bg.jpg", BG_B64)
    local logoAsset = existingAsset("gakho_logo.jpg") -- do intro tạo ra; nếu không có sẽ dùng chữ G

    -- ===== GUI GỐC =====
    local gui = mk("ScreenGui", {
        Name = "GKM_" .. tostring(math.random(100000, 999999)),
        IgnoreGuiInset = true,
        ResetOnSpawn = false,
        DisplayOrder = 999998,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, nil)
    pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
    gui.Parent = guiParent()
    local espFolder = mk("Folder", {Name = "GKE_" .. tostring(math.random(100000, 999999))}, guiParent())

    local holder = mk("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(W, H),
        BackgroundTransparency = 1,
    }, gui)
    local baseScale = mk("UIScale", {}, holder)
    local userScale = 1
    local cam = workspace.CurrentCamera
    local function rescale()
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        baseScale.Scale = math.clamp(math.min(vp.X / (W + 40), vp.Y / (H + 20)), 0.55, 1.25) * userScale
    end
    rescale()
    if cam then track(cam:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)) end

    local main = mk("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = M.BG,
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
    }, holder)
    round(main, 14)
    mk("UIStroke", {Thickness = 2, Color = M.CYAN, Transparency = 0.15}, main)
    local mainPop = mk("UIScale", {Scale = 0}, main)
    tw(mainPop, 0.35, {Scale = 1}, Enum.EasingStyle.Back)

    -- Kéo thả (dùng cho header và nút nổi)
    local function drag(handle, target, onClick)
        local dragging, moved, startIn, startPos = false, false, nil, nil
        handle.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging, moved, startIn, startPos = true, false, input.Position, target.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                        if not moved and onClick then onClick() end
                    end
                end)
            end
        end)
        track(UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local d = input.Position - startIn
                if d.Magnitude > 6 then moved = true end
                if moved then
                    target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
                end
            end
        end))
    end

    local function toggleMenu()
        holder.Visible = not holder.Visible
        if holder.Visible then
            mainPop.Scale = 0.85
            tw(mainPop, 0.25, {Scale = 1}, Enum.EasingStyle.Back)
        end
    end

    -- ===== HEADER (tên menu - KHÔNG có ảnh nền) =====
    local dragZone = mk("Frame", {Size = UDim2.fromOffset(W - 90, 44), BackgroundTransparency = 1}, main)
    drag(dragZone, holder, nil)

    local logoBox = mk("Frame", {
        Position = UDim2.fromOffset(12, 7), Size = UDim2.fromOffset(30, 30),
        BackgroundColor3 = M.ROW, BorderSizePixel = 0,
    }, dragZone)
    round(logoBox, "full")
    mk("UIStroke", {Thickness = 1.5, Color = M.CYAN}, logoBox)
    if logoAsset then
        local li = mk("ImageLabel", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = logoAsset,
            ScaleType = Enum.ScaleType.Crop,
        }, logoBox)
        round(li, "full")
    else
        mk("TextLabel", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "G",
            Font = Enum.Font.GothamBlack, TextSize = 16, TextColor3 = M.WHITE,
        }, logoBox)
    end
    mk("TextLabel", {
        Position = UDim2.fromOffset(52, 5), Size = UDim2.fromOffset(250, 20), BackgroundTransparency = 1,
        Text = "GAKHO HUB", Font = Enum.Font.GothamBlack, TextSize = 17, TextColor3 = M.WHITE,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, dragZone)
    mk("TextLabel", {
        Position = UDim2.fromOffset(52, 24), Size = UDim2.fromOffset(300, 14), BackgroundTransparency = 1,
        Text = "ANTI-CHEAT HUB  •  v1.0", Font = Enum.Font.GothamMedium, TextSize = 10, TextColor3 = M.CYAN,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, dragZone)

    local function headerBtn(text, x, color, cb)
        local b = mk("TextButton", {
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, x, 0, 8), Size = UDim2.fromOffset(30, 28),
            BackgroundColor3 = color, BackgroundTransparency = 0.2, Text = text,
            Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = M.WHITE, AutoButtonColor = true,
        }, main)
        round(b, 8)
        b.Activated:Connect(cb)
        return b
    end
    headerBtn("X", -10, M.RED, function() destroyMenu() end)
    headerBtn("-", -46, M.BTN, function() toggleMenu() end)

    mk("Frame", {
        Position = UDim2.fromOffset(10, 45), Size = UDim2.new(1, -20, 0, 1),
        BackgroundColor3 = M.CYAN, BackgroundTransparency = 0.7, BorderSizePixel = 0,
    }, main)

    -- ===== SIDEBAR (tab - KHÔNG có ảnh nền) =====
    local side = mk("Frame", {
        Position = UDim2.fromOffset(8, 52), Size = UDim2.fromOffset(138, H - 60), BackgroundTransparency = 1,
    }, main)
    mk("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, side)

    -- ===== VÙNG CHỨC NĂNG (có ảnh nền, bo góc khớp menu) =====
    local content = mk("Frame", {
        Position = UDim2.fromOffset(154, 52), Size = UDim2.new(1, -162, 1, -60),
        BackgroundColor3 = M.BG, BackgroundTransparency = 0.2, BorderSizePixel = 0,
        ClipsDescendants = true,
    }, main)
    round(content, 10)
    mk("UIStroke", {Thickness = 1.5, Color = M.CYAN, Transparency = 0.55}, content)
    local bgImg = mk("ImageLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = bgAsset or "",
        ScaleType = Enum.ScaleType.Crop, ZIndex = 1,
    }, content)
    round(bgImg, 10)
    local overlay = mk("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 0.5, BorderSizePixel = 0, ZIndex = 2,
    }, content)
    round(overlay, 10)

    -- ===== BỘ DỰNG TRANG + THÀNH PHẦN =====
    local orderN = 0
    local function nextOrder() orderN = orderN + 1 return orderN end

    local pages, tabBtns, tabBars = {}, {}, {}
    local TAB_NAMES = {"Check Hacker", "Anti Cheat", "ESP", "Player", "Tele", "Setting"}

    local function newPage()
        local sf = mk("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
            ScrollBarThickness = 3, ScrollBarImageColor3 = M.CYAN,
            CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false, ZIndex = 3,
        }, content)
        mk("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, sf)
        mk("UIPadding", {
            PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
            PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 10),
        }, sf)
        return sf
    end

    local function selectTab(name)
        for _, n in ipairs(TAB_NAMES) do
            local on = (n == name)
            tabBtns[n].BackgroundColor3 = on and M.CYAN or M.ROW
            tabBtns[n].BackgroundTransparency = on and 0.72 or 0.45
            tabBtns[n].TextColor3 = on and M.WHITE or M.GRAY
            tabBars[n].Visible = on
            pages[n].Visible = on
        end
    end

    for i, n in ipairs(TAB_NAMES) do
        local b = mk("TextButton", {
            Size = UDim2.new(1, 0, 0, 50), LayoutOrder = i, BackgroundColor3 = M.ROW, BackgroundTransparency = 0.45,
            Text = n, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = M.GRAY, AutoButtonColor = false,
        }, side)
        round(b, 8)
        mk("UIStroke", {Thickness = 1, Color = M.CYAN, Transparency = 0.6, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, b)
        local bar = mk("Frame", {
            Size = UDim2.fromOffset(3, 24), Position = UDim2.new(0, 3, 0.5, -12),
            BackgroundColor3 = M.CYAN, BorderSizePixel = 0, Visible = false,
        }, b)
        round(bar, "full")
        tabBtns[n], tabBars[n] = b, bar
        pages[n] = newPage()
        b.Activated:Connect(function() selectTab(n) end)
    end

    local function border(o, tr, color)
        mk("UIStroke", {
            Thickness = 1, Color = color or M.CYAN, Transparency = tr or 0.5,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }, o)
    end

    local function rowFrame(page, h)
        local r = mk("Frame", {
            Size = UDim2.new(1, 0, 0, h or 38), LayoutOrder = nextOrder(),
            BackgroundColor3 = M.ROW, BackgroundTransparency = 0.25, BorderSizePixel = 0,
        }, page)
        round(r, 8)
        border(r, 0.45)
        return r
    end

    local function addSection(page, text)
        local f = mk("Frame", {Size = UDim2.new(1, 0, 0, 26), LayoutOrder = nextOrder(), BackgroundTransparency = 1}, page)
        local bar = mk("Frame", {
            Position = UDim2.fromOffset(0, 5), Size = UDim2.fromOffset(4, 15),
            BackgroundColor3 = M.CYAN, BorderSizePixel = 0,
        }, f)
        round(bar, "full")
        mk("TextLabel", {
            Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -12, 0, 24), BackgroundTransparency = 1,
            Text = text, Font = Enum.Font.GothamBlack, TextSize = 12, TextColor3 = M.CYAN,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, f)
        mk("Frame", {
            Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1),
            BackgroundColor3 = M.CYAN, BackgroundTransparency = 0.65, BorderSizePixel = 0,
        }, f)
        return f
    end

    local function addInfo(page, text)
        local r = mk("TextLabel", {
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder(),
            BackgroundColor3 = M.ROW, BackgroundTransparency = 0.35, BorderSizePixel = 0,
            Text = text, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = M.GRAY,
            TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
        }, page)
        round(r, 8)
        border(r, 0.6)
        mk("UIPadding", {
            PaddingTop = UDim.new(0, 7), PaddingBottom = UDim.new(0, 7),
            PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
        }, r)
        return r
    end

    local function addToggle(page, text, default, cb)
        local row = rowFrame(page, 38)
        mk("TextLabel", {
            Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -70, 1, 0), BackgroundTransparency = 1,
            Text = text, Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = M.WHITE,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        }, row)
        local sw = mk("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(44, 22),
            BackgroundColor3 = M.OFF, Text = "", AutoButtonColor = false,
        }, row)
        round(sw, "full")
        local knob = mk("Frame", {
            Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(2, 2),
            BackgroundColor3 = M.WHITE, BorderSizePixel = 0,
        }, sw)
        round(knob, "full")
        local state = default and true or false
        local function render(animate)
            local pos = state and UDim2.fromOffset(24, 2) or UDim2.fromOffset(2, 2)
            local col = state and M.CYAN or M.OFF
            if animate then
                tw(knob, 0.15, {Position = pos})
                tw(sw, 0.15, {BackgroundColor3 = col})
            else
                knob.Position = pos
                sw.BackgroundColor3 = col
            end
        end
        render(false)
        sw.Activated:Connect(function()
            state = not state
            render(true)
            cb(state)
        end)
        if state then task.spawn(cb, state) end
        return {
            Set = function(v) state = v and true or false render(true) cb(state) end,
            Get = function() return state end,
        }
    end

    local function addStepper(page, text, min, max, step, default, cb)
        local row = rowFrame(page, 38)
        mk("TextLabel", {
            Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -150, 1, 0), BackgroundTransparency = 1,
            Text = text, Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = M.WHITE,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        }, row)
        local function sbtn(label, x)
            local b = mk("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, x, 0.5, 0), Size = UDim2.fromOffset(30, 26),
                BackgroundColor3 = M.BTN, Text = label, Font = Enum.Font.GothamBold, TextSize = 16,
                TextColor3 = M.WHITE, AutoButtonColor = true,
            }, row)
            round(b, 6)
            return b
        end
        local plus  = sbtn("+", -8)
        local minus = sbtn("-", -92)
        local valLbl = mk("TextLabel", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -40, 0.5, 0), Size = UDim2.fromOffset(48, 26),
            BackgroundTransparency = 1, Text = tostring(default), Font = Enum.Font.Code, TextSize = 14,
            TextColor3 = M.CYAN,
        }, row)
        local val = default
        local function setv(v)
            val = math.clamp(v, min, max)
            valLbl.Text = tostring(val)
            cb(val)
        end
        plus.Activated:Connect(function() setv(val + step) end)
        minus.Activated:Connect(function() setv(val - step) end)
        return {Set = setv, Get = function() return val end}
    end

    local function addButton(page, text, cb, color)
        local b = mk("TextButton", {
            Size = UDim2.new(1, 0, 0, 36), LayoutOrder = nextOrder(),
            BackgroundColor3 = color or M.BTN, BackgroundTransparency = 0.1, Text = text,
            Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = M.WHITE, AutoButtonColor = true,
        }, page)
        round(b, 8)
        border(b, 0.3)
        b.Activated:Connect(function() cb(b) end)
        return b
    end

    -- Nhiều nút nằm cùng một hàng: defs = {{text, callback, color}, ...}
    local function addButtonRow(page, defs)
        local row = mk("Frame", {
            Size = UDim2.new(1, 0, 0, 36), LayoutOrder = nextOrder(), BackgroundTransparency = 1,
        }, page)
        mk("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, row)
        local n = #defs
        for i, d in ipairs(defs) do
            local b = mk("TextButton", {
                Size = UDim2.new(1 / n, -(6 * (n - 1)) / n, 1, 0), LayoutOrder = i,
                BackgroundColor3 = d[3] or M.BTN, BackgroundTransparency = 0.1, Text = d[1],
                Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = M.WHITE, AutoButtonColor = true,
                TextWrapped = true,
            }, row)
            round(b, 8)
            border(b, 0.3)
            b.Activated:Connect(function() d[2](b) end)
        end
        return row
    end

    local function addListHolder(page)
        local h = mk("Frame", {
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder(),
            BackgroundTransparency = 1,
        }, page)
        mk("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, h)
        return h
    end

    -- ===== TIỆN ÍCH NGƯỜI CHƠI =====
    local function myChar() return LP.Character end
    local function myHum() local c = LP.Character return c and c:FindFirstChildOfClass("Humanoid") end
    local function myHrp() local c = LP.Character return c and c:FindFirstChild("HumanoidRootPart") end

    local function teleportTo(plr)
        local c = plr.Character
        local hrp = c and c:FindFirstChild("HumanoidRootPart")
        local mc = myChar()
        if hrp and mc then
            pcall(function() mc:PivotTo(hrp.CFrame * CFrame.new(0, 0, 3)) end)
        else
            notify("Gakho Hub", "Không dịch chuyển được tới " .. plr.Name)
        end
    end

    local spectating = nil
    local function stopSpectate()
        spectating = nil
        local h = myHum()
        if h and workspace.CurrentCamera then workspace.CurrentCamera.CameraSubject = h end
    end
    local function spectate(plr)
        if spectating == plr then stopSpectate() return end
        local c = plr.Character
        local h = c and c:FindFirstChildOfClass("Humanoid")
        if h and workspace.CurrentCamera then
            spectating = plr
            workspace.CurrentCamera.CameraSubject = h
        end
    end

    -- Hàng người chơi (dùng cho tab Tele)
    local function playerRow(parent, plr)
        local row = mk("Frame", {
            Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = M.ROW,
            BackgroundTransparency = 0.25, BorderSizePixel = 0, LayoutOrder = nextOrder(),
        }, parent)
        round(row, 8)
        border(row, 0.45)
        mk("TextLabel", {
            Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -76, 1, 0),
            BackgroundTransparency = 1, Text = plr.DisplayName .. "  (@" .. plr.Name .. ")",
            Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = M.WHITE,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
        }, row)
        local tb = mk("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(54, 26),
            BackgroundColor3 = M.BTN, Text = "Tele", Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = M.WHITE,
        }, row)
        round(tb, 6)
        tb.Activated:Connect(function() teleportTo(plr) end)
        return row
    end

    -- =====================================================
    -- TAB 1: CHECK HACKER  (hồ sơ kiểu CCCD: avatar + tên + @ + lý do, tối đa 3 người)
    -- =====================================================
    local pH = pages["Check Hacker"]
    local Scan = {}        -- [Player] = bản ghi theo dõi
    local scanOn, notifyOn = true, false

    local NEED   = {Speed = 4, Fly = 4, Teleport = 1, WalkSpeed = 3}
    local WEIGHT = {Speed = 2, Fly = 3, Teleport = 6, WalkSpeed = 2}
    local REASON = {
        Speed = "Di chuyển quá nhanh", Fly = "Bay lơ lửng trên không",
        Teleport = "Dịch chuyển tức thời", WalkSpeed = "Tốc độ đi bộ cao bất thường",
    }

    local function newRec(char)
        return {char = char, count = {}, last = {}, airT = 0, notified = false, grace = os.clock() + 2.5}
    end
    local function flagText(rec)
        if not rec then return nil end
        local now = os.clock()
        local parts = {}
        for kind, c in pairs(rec.count) do
            if now - (rec.last[kind] or 0) > 120 then
                rec.count[kind] = nil
            elseif c >= (NEED[kind] or 3) then
                parts[#parts + 1] = kind .. " x" .. c
            end
        end
        table.sort(parts)
        if #parts == 0 then return nil end
        return table.concat(parts, " • ")
    end
    local function isFlagged(plr) return flagText(Scan[plr]) ~= nil end

    -- Điểm nghi ngờ + lý do dễ đọc
    local function suspectInfo(rec)
        local now = os.clock()
        local score, reasons = 0, {}
        for kind, c in pairs(rec.count) do
            if now - (rec.last[kind] or 0) <= 120 and c >= (NEED[kind] or 3) then
                score = score + math.min(c, 20) * (WEIGHT[kind] or 2)
                reasons[#reasons + 1] = (REASON[kind] or kind) .. " (x" .. c .. ")"
            end
        end
        table.sort(reasons)
        return score, table.concat(reasons, ", ")
    end

    local function addHit(plr, rec, kind)
        rec.count[kind] = (rec.count[kind] or 0) + 1
        rec.last[kind] = os.clock()
        if notifyOn and not rec.notified and flagText(rec) then
            rec.notified = true
            notify("Gakho Hub - Nghi ngờ hacker", plr.DisplayName .. ": " .. flagText(rec))
        end
    end

    local IGNORE_STATE = {
        [Enum.HumanoidStateType.Seated] = true, [Enum.HumanoidStateType.Climbing] = true,
        [Enum.HumanoidStateType.Swimming] = true, [Enum.HumanoidStateType.Dead] = true,
        [Enum.HumanoidStateType.Ragdoll] = true, [Enum.HumanoidStateType.Flying] = true,
    }

    local function sample()
        local now = os.clock()
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LP then
                local char = plr.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local rec = Scan[plr]
                if (not rec) or rec.char ~= char then
                    rec = newRec(char)
                    Scan[plr] = rec
                end
                if hrp and hum and hum.Health > 0 then
                    local pos = hrp.Position
                    if rec.pos and rec.t and now > rec.grace then
                        local dt = now - rec.t
                        if dt > 0.05 then
                            local d = pos - rec.pos
                            local hor = Vector3.new(d.X, 0, d.Z).Magnitude / dt
                            local vy = d.Y / dt
                            local seated = hum.SeatPart ~= nil
                            if d.Magnitude > 120 and dt < 1.2 and not seated then
                                addHit(plr, rec, "Teleport")
                            elseif hor > 48 and not seated then
                                addHit(plr, rec, "Speed")
                            end
                            if hum.WalkSpeed > 40 and not seated then
                                addHit(plr, rec, "WalkSpeed")
                            end
                            local st = hum:GetState()
                            if hum.FloorMaterial == Enum.Material.Air and not seated
                                and not IGNORE_STATE[st] and math.abs(vy) < 3 then
                                rec.airT = rec.airT + dt
                            else
                                rec.airT = 0
                            end
                            if rec.airT > 2 then addHit(plr, rec, "Fly") end
                        end
                    end
                    rec.pos, rec.t = pos, now
                else
                    rec.pos, rec.t = nil, nil
                end
            end
        end
    end

    -- Avatar + escape RichText
    local avatarCache = {}
    local function getAvatar(userId)
        if avatarCache[userId] then return avatarCache[userId] end
        local ok, url = pcall(function()
            return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
        end)
        if ok and url then
            avatarCache[userId] = url
            return url
        end
        return "rbxthumb://type=AvatarHeadShot&id=" .. tostring(userId) .. "&w=150&h=150"
    end
    local function esc(t)
        return (tostring(t):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
    end

    -- Một thẻ "căn cước nghi ngờ"
    local function buildCard(parent, index)
        local slot = {index = index}
        local card = mk("Frame", {
            Size = UDim2.new(1, 0, 0, 104), LayoutOrder = nextOrder(),
            BackgroundColor3 = Color3.fromRGB(14, 12, 28), BackgroundTransparency = 0.1,
            BorderSizePixel = 0, ClipsDescendants = true,
        }, parent)
        round(card, 10)
        slot.stroke = mk("UIStroke", {
            Thickness = 2, Color = M.OFF, ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }, card)
        slot.strip = mk("Frame", {
            Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = M.OFF, BackgroundTransparency = 0.45, BorderSizePixel = 0,
        }, card)
        mk("TextLabel", {
            Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -170, 1, 0), BackgroundTransparency = 1,
            Text = "HỒ SƠ NGHI NGỜ", Font = Enum.Font.GothamBlack, TextSize = 11, TextColor3 = M.WHITE,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, slot.strip)
        slot.rank = mk("TextLabel", {
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 0), Size = UDim2.fromOffset(150, 22),
            BackgroundTransparency = 1, Text = "#" .. index, Font = Enum.Font.GothamBlack, TextSize = 12,
            TextColor3 = M.WHITE, TextXAlignment = Enum.TextXAlignment.Right,
        }, slot.strip)
        slot.av = mk("ImageLabel", {
            Position = UDim2.fromOffset(10, 30), Size = UDim2.fromOffset(64, 68), BackgroundColor3 = M.ROW,
            BorderSizePixel = 0, Image = "", ScaleType = Enum.ScaleType.Crop,
        }, card)
        round(slot.av, 6)
        border(slot.av, 0.2)
        local function line(y, h, wrap)
            return mk("TextLabel", {
                Position = UDim2.fromOffset(86, y), Size = UDim2.new(1, -156, 0, h), BackgroundTransparency = 1,
                Text = "", RichText = true, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = M.WHITE,
                TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
                TextWrapped = wrap, TextTruncate = Enum.TextTruncate.AtEnd,
            }, card)
        end
        slot.nameL   = line(28, 18, false)
        slot.userL   = line(47, 16, false)
        slot.reasonL = line(65, 34, true)
        local function sbtn(text, y, color, cb)
            local b = mk("TextButton", {
                AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, y), Size = UDim2.fromOffset(54, 28),
                BackgroundColor3 = color, Text = text, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = M.WHITE,
            }, card)
            round(b, 6)
            b.Activated:Connect(cb)
            return b
        end
        slot.xem  = sbtn("Xem", 30, Color3.fromRGB(80, 66, 160), function() if slot.plr then spectate(slot.plr) end end)
        slot.tele = sbtn("Tele", 64, M.BTN, function() if slot.plr then teleportTo(slot.plr) end end)
        return slot
    end

    local GRAYC = '<font color="#8CA0C0">'
    local function setSlot(slot, plr, reason, score)
        if not plr then
            slot.plr, slot.userId = nil, nil
            slot.av.Image = ""
            slot.nameL.Text   = GRAYC .. 'Tên:</font> <font color="#566783">—</font>'
            slot.userL.Text   = GRAYC .. '@:</font> <font color="#566783">—</font>'
            slot.reasonL.Text = GRAYC .. 'Lý do:</font> <font color="#566783">Ô trống - chưa có ai đáng nghi</font>'
            slot.stroke.Color = M.OFF
            slot.strip.BackgroundColor3 = M.OFF
            slot.rank.Text = "#" .. slot.index
            slot.xem.Visible, slot.tele.Visible = false, false
            return
        end
        slot.plr = plr
        slot.nameL.Text   = GRAYC .. 'Tên:</font> <b>' .. esc(plr.DisplayName) .. '</b>'
        slot.userL.Text   = GRAYC .. '@:</font> <b>@' .. esc(plr.Name) .. '</b>'
        slot.reasonL.Text = '<font color="#FF8095">Lý do:</font> ' .. esc(reason)
        slot.stroke.Color = M.RED
        slot.strip.BackgroundColor3 = M.RED
        slot.rank.Text = "#" .. slot.index .. "  •  " .. tostring(score) .. " điểm"
        slot.xem.Visible, slot.tele.Visible = true, true
        if slot.userId ~= plr.UserId then
            slot.userId = plr.UserId
            slot.av.Image = ""
            local uid = plr.UserId
            task.spawn(function()
                local url = getAvatar(uid)
                if slot.userId == uid and alive then slot.av.Image = url end
            end)
        end
    end

    addSection(pH, "HỒ SƠ NGHI NGỜ  •  TOP 3")
    local slots = {}
    for i = 1, 3 do
        slots[i] = buildCard(pH, i)
        setSlot(slots[i], nil)
    end
    addSection(pH, "CÀI ĐẶT QUÉT")
    addToggle(pH, "Quét tự động", true, function(v) scanOn = v end)
    addToggle(pH, "Thông báo khi phát hiện", false, function(v) notifyOn = v end)
    addInfo(pH, "Chỉ là NGHI NGỜ: có thể nhầm với xe, kỹ năng hoặc lag. Hồ sơ tự xếp theo điểm nghi ngờ cao nhất.")

    local function updateCards()
        local list = {}
        for plr, rec in pairs(Scan) do
            if plr.Parent == Players then
                local score, reason = suspectInfo(rec)
                if score > 0 then list[#list + 1] = {plr = plr, score = score, reason = reason} end
            end
        end
        table.sort(list, function(a, b) return a.score > b.score end)
        for i = 1, 3 do
            local e = list[i]
            if e then setSlot(slots[i], e.plr, e.reason, e.score) else setSlot(slots[i], nil) end
        end
    end

    task.spawn(function()
        while alive do
            if scanOn then pcall(sample) end
            task.wait(0.25)
        end
    end)
    task.spawn(function()
        while alive do
            pcall(updateCards)
            task.wait(0.6)
        end
    end)

    -- =====================================================
    -- TAB 2: ANTI CHEAT (bảo vệ bản thân)
    -- =====================================================
    local pA = pages["Anti Cheat"]
    local AC = {fling = false, void = false, afk = false}
    addSection(pA, "BẢO VỆ CHỦ ĐỘNG")
    addToggle(pA, "Anti-Fling (chống bị hất văng)", false, function(v) AC.fling = v end)
    addToggle(pA, "Anti-Void (chống rơi khỏi map)", false, function(v) AC.void = v end)
    addToggle(pA, "Anti-AFK (không bị kick AFK)", false, function(v) AC.afk = v end)
    addInfo(pA, "Dùng độc trị độc: các lớp bảo vệ chạy ngay trên máy bạn. Anti-Fling cũng tắt va chạm với người chơi khác.")

    local lastSafe, safeT = nil, 0
    track(RunService.Heartbeat:Connect(function(dt)
        local hrp, hum = myHrp(), myHum()
        if not hrp then return end
        if AC.fling then
            if hrp.AssemblyAngularVelocity.Magnitude > 60 or hrp.AssemblyLinearVelocity.Magnitude > 160 then
                hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                hrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
            end
        end
        if AC.void then
            safeT = safeT + dt
            if hum and hum.FloorMaterial ~= Enum.Material.Air and safeT > 0.5 then
                safeT = 0
                lastSafe = hrp.CFrame
            end
            if lastSafe and hrp.Position.Y < workspace.FallenPartsDestroyHeight + 60 then
                hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                hrp.CFrame = lastSafe + Vector3.new(0, 4, 0)
            end
        end
    end))
    track(RunService.Stepped:Connect(function()
        if not AC.fling then return end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LP and plr.Character then
                for _, p in ipairs(plr.Character:GetChildren()) do
                    if p:IsA("BasePart") then p.CanCollide = false end
                end
            end
        end
    end))
    local okVU, VirtualUser = pcall(function() return game:GetService("VirtualUser") end)
    track(LP.Idled:Connect(function()
        if AC.afk and okVU then
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new(0, 0))
            end)
        end
    end))

    -- =====================================================
    -- TAB 3: ESP
    -- =====================================================
    local pE = pages["ESP"]
    local espHL, espName, onlySus, maxDist = false, false, false, 1000
    local espObjs = {}

    addSection(pE, "HIỂN THỊ")
    addToggle(pE, "ESP Highlight (viền + tô màu)", false, function(v) espHL = v end)
    addToggle(pE, "ESP Tên + khoảng cách", false, function(v) espName = v end)
    addToggle(pE, "Chỉ hiện người nghi hacker", false, function(v) onlySus = v end)
    addSection(pE, "TUỲ CHỈNH")
    addStepper(pE, "Khoảng cách tối đa", 100, 3000, 100, 1000, function(v) maxDist = v end)
    addInfo(pE, "Người bị nghi hacker ở tab Check Hacker sẽ được tô màu đỏ.")

    local function removeEsp(plr)
        local o = espObjs[plr]
        if o then
            if o.hl then pcall(function() o.hl:Destroy() end) end
            if o.bb then pcall(function() o.bb:Destroy() end) end
            espObjs[plr] = nil
        end
    end

    local function updateEsp()
        local myPos = myHrp() and myHrp().Position
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LP then
                local char = plr.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local sus = isFlagged(plr)
                local want = (espHL or espName) and hrp ~= nil and ((not onlySus) or sus)
                if not want then
                    removeEsp(plr)
                else
                    local o = espObjs[plr]
                    if o and o.char ~= char then removeEsp(plr) o = nil end
                    if not o then o = {char = char} espObjs[plr] = o end
                    local col = sus and M.RED or M.CYAN
                    local dist = myPos and math.floor((myPos - hrp.Position).Magnitude) or 0
                    local inRange = dist <= maxDist
                    if espHL and inRange then
                        if not o.hl then
                            o.hl = mk("Highlight", {
                                Adornee = char, FillTransparency = 0.6, OutlineTransparency = 0,
                                DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
                            }, espFolder)
                        end
                        o.hl.FillColor = col
                        o.hl.OutlineColor = col
                    elseif o.hl then
                        o.hl:Destroy()
                        o.hl = nil
                    end
                    if espName and inRange then
                        if not o.bb then
                            o.bb = mk("BillboardGui", {
                                Adornee = hrp, Size = UDim2.fromOffset(150, 30), StudsOffset = Vector3.new(0, 3.2, 0),
                                AlwaysOnTop = true, ResetOnSpawn = false,
                            }, espFolder)
                            o.lbl = mk("TextLabel", {
                                Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.GothamBold,
                                TextSize = 13, TextStrokeTransparency = 0.4, TextColor3 = col,
                            }, o.bb)
                        end
                        o.lbl.Text = plr.DisplayName .. " [" .. dist .. "m]" .. (sus and " !" or "")
                        o.lbl.TextColor3 = col
                    elseif o.bb then
                        o.bb:Destroy()
                        o.bb, o.lbl = nil, nil
                    end
                end
            end
        end
    end

    task.spawn(function()
        while alive do
            pcall(updateEsp)
            task.wait(0.25)
        end
    end)

    -- =====================================================
    -- TAB 4: PLAYER
    -- =====================================================
    local pP = pages["Player"]
    local P = {speed = 16, jump = 50, inf = false, noclip = false}

    addSection(pP, "KHẢ NĂNG")
    addToggle(pP, "Xuyên tường (Noclip)", false, function(v) P.noclip = v end)
    addToggle(pP, "Nhảy vô hạn", false, function(v) P.inf = v end)
    addSection(pP, "CHỈ SỐ NHÂN VẬT")
    addStepper(pP, "Tốc độ chạy", 16, 200, 8, 16, function(v) P.speed = v end)
    addStepper(pP, "Sức nhảy", 50, 300, 25, 50, function(v) P.jump = v end)
    addInfo(pP, "Một số game có thể tự đặt lại chỉ số của bạn.")

    task.spawn(function()
        while alive do
            local h = myHum()
            if h then
                if P.speed ~= 16 then h.WalkSpeed = P.speed end
                if P.jump ~= 50 then h.UseJumpPower = true h.JumpPower = P.jump end
            end
            task.wait(0.3)
        end
    end)
    track(UserInputService.JumpRequest:Connect(function()
        if P.inf then
            local h = myHum()
            if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
        end
    end))
    track(RunService.Stepped:Connect(function()
        if P.noclip then
            local c = myChar()
            if c then
                for _, p in ipairs(c:GetDescendants()) do
                    if p:IsA("BasePart") then p.CanCollide = false end
                end
            end
        end
    end))

    -- =====================================================
    -- TAB 5: TELE
    -- =====================================================
    local pT = pages["Tele"]
    local savedCF = nil
    addSection(pT, "ĐIỂM ĐÁNH DẤU")
    addButtonRow(pT, {
        {"Lưu vị trí", function()
            local hrp = myHrp()
            if hrp then
                savedCF = hrp.CFrame
                notify("Gakho Hub", "Đã lưu vị trí.")
            end
        end},
        {"Về vị trí lưu", function()
            local c = myChar()
            if savedCF and c then c:PivotTo(savedCF + Vector3.new(0, 3, 0))
            else notify("Gakho Hub", "Chưa lưu vị trí nào.") end
        end},
        {"Về Spawn", function()
            local sp
            for _, d in ipairs(workspace:GetDescendants()) do
                if d:IsA("SpawnLocation") then sp = d break end
            end
            local c = myChar()
            if sp and c then c:PivotTo(sp.CFrame + Vector3.new(0, 5, 0))
            else notify("Gakho Hub", "Không tìm thấy điểm hồi sinh.") end
        end},
    })
    addSection(pT, "BAY TỚI NGƯỜI CHƠI")
    local tList = addListHolder(pT)
    local tRows = {}
    local function refreshTele()
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LP and not tRows[plr] then
                tRows[plr] = playerRow(tList, plr)
            end
        end
    end
    refreshTele()
    track(Players.PlayerAdded:Connect(function() task.wait(0.5) refreshTele() end))

    -- Dọn khi người chơi rời
    track(Players.PlayerRemoving:Connect(function(plr)
        Scan[plr] = nil
        removeEsp(plr)
        if tRows[plr] then tRows[plr]:Destroy() tRows[plr] = nil end
        if spectating == plr then stopSpectate() end
    end))

    -- =====================================================
    -- TAB 6: SETTING
    -- =====================================================
    local pS = pages["Setting"]
    addSection(pS, "GIAO DIỆN")
    addStepper(pS, "Độ mờ nền menu (%)", 0, 60, 5, 12, function(v) main.BackgroundTransparency = v / 100 end)
    addStepper(pS, "Độ tối nền ảnh (%)", 20, 80, 10, 50, function(v) overlay.BackgroundTransparency = 1 - v / 100 end)
    addToggle(pS, "Hiện ảnh nền", true, function(v) bgImg.Visible = v end)
    addStepper(pS, "Cỡ menu (%)", 70, 130, 10, 100, function(v) userScale = v / 100 rescale() end)
    addSection(pS, "MENU")
    addButtonRow(pS, {
        {"Ẩn menu", function() toggleMenu() end},
        {"Đóng và xoá menu", function() destroyMenu() end, Color3.fromRGB(150, 50, 60)},
    })
    addInfo(pS, "Gakho Hub v1.0. Kéo thanh tiêu đề để di chuyển menu; chạm nút tròn bên trái để mở lại khi đã ẩn.")

    -- ===== NÚT NỔI MỞ/ẨN MENU =====
    local fab = mk("ImageButton", {
        Size = UDim2.fromOffset(46, 46), Position = UDim2.new(0, 14, 0.5, -23),
        BackgroundColor3 = M.BG, AutoButtonColor = false, Image = logoAsset or "",
        ScaleType = Enum.ScaleType.Crop, ZIndex = 50,
    }, gui)
    round(fab, "full")
    mk("UIStroke", {Thickness = 2, Color = M.CYAN}, fab)
    if not logoAsset then
        mk("TextLabel", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "G",
            Font = Enum.Font.GothamBlack, TextSize = 22, TextColor3 = M.WHITE,
        }, fab)
    end
    drag(fab, fab, toggleMenu)

    -- ===== DỌN DẸP =====
    destroyMenu = function()
        alive = false
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        for plr in pairs(espObjs) do removeEsp(plr) end
        pcall(stopSpectate)
        local h = myHum()
        if h then
            if P.speed ~= 16 then h.WalkSpeed = 16 end
            if P.jump ~= 50 then h.JumpPower = 50 end
        end
        pcall(function() espFolder:Destroy() end)
        pcall(function() gui:Destroy() end)
        if genv.GakhoMenuCleanup == destroyMenu then genv.GakhoMenuCleanup = nil end
    end
    genv.GakhoMenuCleanup = destroyMenu

    selectTab("Check Hacker")
end

local function OpenMainMenu()
    local ok, err = pcall(GakhoOpenMenu)
    if not ok then
        warn("[GakhoHub Menu] lỗi:", err)
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "Gakho Hub - lỗi menu", Text = tostring(err):sub(1, 180), Duration = 10,
            })
        end)
    end
end

local ok, err = pcall(RunIntro, OpenMainMenu)
if not ok then
    warn("[GakhoHub Intro] lỗi:", err)
    for _, g in ipairs(getParent():GetChildren()) do
        if g:IsA("ScreenGui") and g.Name:sub(1, 3) == "GK_" then g:Destroy() end
    end
    OpenMainMenu()
end
