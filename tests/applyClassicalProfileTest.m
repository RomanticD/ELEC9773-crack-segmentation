classdef applyClassicalProfileTest < matlab.unittest.TestCase
    %applyClassicalProfileTest Tests dataset-aware classical presets.

    methods (TestClassSetup)
        function addSourceToPath(testCase)
            projectRoot = fileparts(fileparts(mfilename("fullpath")));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(projectRoot, "src"), IncludingSubfolders=true));
        end
    end

    methods (Test)
        function testCrack500CropProfile(testCase)
            projectRoot = fileparts(fileparts(mfilename("fullpath")));
            cfg = crack.defaultConfig(projectRoot);

            [cfg, profile] = crack.applyClassicalProfile( ...
                cfg, "CRACK500", "crops");

            testCase.verifyEqual(profile.Name, "crack500-crops-v2");
            testCase.verifyEqual(cfg.Preprocess.GaussianSigma, 2.0, AbsTol=1e-12);
            testCase.verifyEqual(cfg.Preprocess.EnhancementBlend, 0.50, AbsTol=1e-12);
            testCase.verifyEqual(cfg.Classical.SauvolaK, 0.20, AbsTol=1e-12);
            testCase.verifyEqual(cfg.Classical.WindowSize, 125);
            testCase.verifyEqual(cfg.Classical.MinArea, 1500);
            testCase.verifyEqual(cfg.Classical.MinMajorAxisLength, 0);
            testCase.verifyEqual(cfg.Classical.CloseRadius, 4);
        end

        function testCrack500FullProfileResetsPreprocessing(testCase)
            projectRoot = fileparts(fileparts(mfilename("fullpath")));
            cfg = crack.defaultConfig(projectRoot);
            cfg = crack.applyClassicalProfile(cfg, "CRACK500", "crops");

            [cfg, profile] = crack.applyClassicalProfile( ...
                cfg, "CRACK500", "full");

            defaults = crack.defaultConfig(projectRoot);
            testCase.verifyEqual(profile.Name, "crack500-full-v2");
            testCase.verifyEqual(cfg.Preprocess, defaults.Preprocess);
            testCase.verifyEqual(cfg.Classical.SauvolaK, 0.05, AbsTol=1e-12);
            testCase.verifyEqual(cfg.Classical.WindowSize, 51);
            testCase.verifyEqual(cfg.Classical.MinArea, 100);
            testCase.verifyEqual(cfg.Classical.MinMajorAxisLength, 60);
            testCase.verifyEqual(cfg.Classical.CloseRadius, 4);
        end

        function testBaselineProfileRestoresDefaults(testCase)
            projectRoot = fileparts(fileparts(mfilename("fullpath")));
            cfg = crack.defaultConfig(projectRoot);
            cfg = crack.applyClassicalProfile(cfg, "CRACK500", "crops");

            [cfg, profile] = crack.applyClassicalProfile(cfg, "CFD", "crops");

            defaults = crack.defaultConfig(projectRoot);
            testCase.verifyEqual(profile.Name, "baseline-v1");
            testCase.verifyEqual(cfg.Preprocess, defaults.Preprocess);
            testCase.verifyEqual(cfg.Classical, defaults.Classical);
        end

        function testUnsupportedCrack500VariantErrors(testCase)
            projectRoot = fileparts(fileparts(mfilename("fullpath")));
            cfg = crack.defaultConfig(projectRoot);

            testCase.verifyError( ...
                @() crack.applyClassicalProfile(cfg, "CRACK500", "tiles"), ...
                "crack:UnsupportedDatasetVariant");
        end
    end
end
